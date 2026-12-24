use std::path::{Path, PathBuf};

/// 判断 exe 是否位于 MSIX 包目录（`...\WindowsApps\...`），该目录只读，数据必须另放。
fn is_packaged_install(dir: &Path) -> bool {
    dir.components().any(|component| {
        component
            .as_os_str()
            .to_string_lossy()
            .eq_ignore_ascii_case("WindowsApps")
    })
}

/// 读取 Inno Setup 安装版写入的 `install.ini`（`[Paths]` 下的 `DataRoot`）。
/// 便携版没有这个文件，仍保持 exe 同级的全相对路径布局。
fn read_installed_data_root(dir: &Path) -> Option<PathBuf> {
    let bytes = std::fs::read(dir.join("install.ini")).ok()?;
    // Inno 的 SaveStringToFile 按系统 ANSI（如中文 Windows 的 GBK）写盘，手动编辑则可能是 UTF-8
    let (raw, _) = crate::log_tail::decode(&bytes);
    let raw = raw.strip_prefix('\u{feff}').unwrap_or(&raw);
    let mut in_paths = false;
    for line in raw.lines() {
        let line = line.trim();
        if line.starts_with('[') {
            in_paths = line.eq_ignore_ascii_case("[paths]");
            continue;
        }
        if !in_paths || line.starts_with(';') || line.starts_with('#') {
            continue;
        }
        let Some((key, value)) = line.split_once('=') else {
            continue;
        };
        if key.trim().eq_ignore_ascii_case("DataRoot") {
            let value = value.trim();
            if value.is_empty() {
                return None;
            }
            let path = PathBuf::from(value);
            return Some(if path.is_absolute() { path } else { dir.join(path) });
        }
    }
    None
}

/// 目录布局：`<root>/bin`、`<root>/data`、`<root>/logs`、`<root>/Extensions`、`<root>/WWW`。
///
/// 优先级：`DEVDATAPOD_ROOT`（开发/测试）> 安装版 `install.ini` 的 `DataRoot`
/// > MSIX 商店的 `%LOCALAPPDATA%\devdatapod` > exe 所在目录（绿色便携版）。
/// 安装版与商店版把数据放到安装目录之外，避免 `Program Files` / `WindowsApps` 只读无法写配置。
/// 商店版配合清单中的 `unvirtualizedResources` 能力使用真实 `%LOCALAPPDATA%`；
/// 若系统不支持该能力，Windows 会自动重定向到 `Packages\<PFN>\LocalCache\Local\devdatapod`。
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Paths {
    root: PathBuf,
}

impl Paths {
    pub fn at(root: impl Into<PathBuf>) -> Self {
        Paths {
            root: root.into(),
        }
    }

    pub fn discover() -> Self {
        if let Ok(override_root) = std::env::var("DEVDATAPOD_ROOT") {
            if !override_root.is_empty() && Path::new(&override_root).exists() {
                return Paths::at(override_root);
            }
        }
        let exe = std::env::current_exe().unwrap_or_else(|_| PathBuf::from("."));
        let mut dir = exe.parent().unwrap_or(Path::new(".")).to_path_buf();
        if dir
            .file_name()
            .map(|name| name.to_string_lossy().eq_ignore_ascii_case("bin"))
            .unwrap_or(false)
        {
            if let Some(parent) = dir.parent() {
                dir = parent.to_path_buf();
            }
        }
        if let Some(data_root) = read_installed_data_root(&dir) {
            return Paths::at(data_root);
        }
        if is_packaged_install(&dir) {
            if let Ok(local) = std::env::var("LOCALAPPDATA") {
                if !local.is_empty() {
                    return Paths::at(PathBuf::from(local).join("devdatapod"));
                }
            }
        }
        Paths::at(dir)
    }

    pub fn root(&self) -> &Path {
        &self.root
    }

    pub fn bin_dir(&self) -> PathBuf {
        self.root.join("bin")
    }
    pub fn data_dir(&self) -> PathBuf {
        self.root.join("data")
    }
    pub fn logs_dir(&self) -> PathBuf {
        self.root.join("logs")
    }
    pub fn extensions_dir(&self) -> PathBuf {
        self.root.join("Extensions")
    }
    pub fn www_dir(&self) -> PathBuf {
        self.root.join("WWW")
    }
    pub fn downloads_dir(&self) -> PathBuf {
        self.data_dir().join("downloads")
    }

    /// Resolve a path stored relative to the install root. Absolute paths are returned as
    /// given, so a user-entered absolute site root keeps working.
    pub fn resolve(&self, stored: &str) -> PathBuf {
        let path = Path::new(stored);
        if path.is_absolute() {
            path.to_path_buf()
        } else {
            self.root.join(path)
        }
    }

    pub fn ensure_writable_dirs(&self) -> bool {
        let data = std::fs::create_dir_all(self.data_dir()).is_ok();
        let logs = std::fs::create_dir_all(self.logs_dir()).is_ok();
        data && logs
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_utf8_bom_data_root_with_non_ascii_path() {
        let dir = std::env::temp_dir().join(format!("ddp-paths-test-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(
            dir.join("install.ini"),
            "\u{feff}[Paths]\r\n; comment\r\nDataRoot = D:\\开发数据\\devdatapod\r\n",
        )
        .unwrap();

        assert_eq!(
            read_installed_data_root(&dir),
            Some(PathBuf::from("D:\\开发数据\\devdatapod"))
        );
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[cfg(windows)]
    #[test]
    fn reads_ansi_gbk_data_root_written_by_inno() {
        let dir = std::env::temp_dir().join(format!("ddp-paths-gbk-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let mut content = b"[Paths]\r\nDataRoot=D:\\".to_vec();
        content.extend_from_slice(&[0xD6, 0xD0, 0xCE, 0xC4, 0xC4, 0xBF, 0xC2, 0xBC]);
        content.extend_from_slice(b"\r\n");
        std::fs::write(dir.join("install.ini"), content).unwrap();

        assert_eq!(
            read_installed_data_root(&dir),
            Some(PathBuf::from("D:\\中文目录"))
        );
        std::fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn resolves_relative_data_root_and_ignores_missing_key() {
        let dir = std::env::temp_dir().join(format!("ddp-paths-rel-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();

        std::fs::write(dir.join("install.ini"), "[Paths]\nDataRoot = pod-data\n").unwrap();
        assert_eq!(read_installed_data_root(&dir), Some(dir.join("pod-data")));

        std::fs::write(dir.join("install.ini"), "[Other]\nDataRoot = ignored\n").unwrap();
        assert_eq!(read_installed_data_root(&dir), None);
        assert_eq!(read_installed_data_root(&dir.join("missing")), None);

        std::fs::remove_dir_all(&dir).unwrap();
    }
}
