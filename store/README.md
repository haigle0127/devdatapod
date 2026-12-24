# devdatapod — Microsoft Store 上架包

这个目录包含把 devdatapod 发布到微软商店所需的全部材料：**MSIX 打包脚本与清单、图标/商店图、
真实界面截图、中英文商店文案、隐私政策模板、Partner Center 逐字段填写指南**。

## 目录

| 路径 | 用途 |
|---|---|
| `msix/Package.appxmanifest` | MSIX 清单模板；用 Partner Center 的真实身份值替换 `__TOKEN__` |
| `msix/make-assets.ps1` | 从 `logo.ico` 生成全套图标（含 scale-125/150/200/400）与商店推广图 |
| `msix/build-msix.ps1` | 一键：构建 release → 118 项自检 → 生成图标 → MakePri → MakeAppx →（可选）签名 |
| `msix/Assets/` | 构建时生成的包内图标（已 gitignore，无需提交） |
| `assets/` | 构建时生成的商店图（已 gitignore，无需提交） |
| `screenshots/prepare-demo.ps1` | 把本机参考组件注册进截图用的临时 root，让首页有真实服务行 |
| `screenshots/capture.ps1` | 启动应用并截取四个页面的可复现脚本 |
| `screenshots/01-home.png` … `04-settings.png` | 真实界面截图（1666×1046 / 1931×1055 PNG，均 ≥1366×768） |
| `listing/zh-CN.md` / `en-US.md` | 中文/英文商店文案（名称、简介、完整描述、功能点、关键词、新功能） |
| `listing/privacy-policy.md` | 隐私政策**唯一真源**（中英双语）— 改完运行 `docs\build-site.ps1` 发布 |
| `listing/submission-fields.md` | Partner Center 每个字段填什么 + 认证说明文字 |
| `CHECKLIST.md` | 从账号到提交的完整清单 |

## 3 分钟走通本地构建

```powershell
# 本地测试身份即可出包（Store 提交前必须换成真实身份）
powershell -File store\msix\build-msix.ps1

# 产物：dist\msix\DevDataPod-v2.1.1.0-DevDataPod.LocalTest.msix
```

提交前用真实身份：真实值已写入 `msix/identity.json`，直接跑同一条命令即可（命令行参数仍可临时覆盖）：

```powershell
powershell -File store\msix\build-msix.ps1
```

应用已在 Partner Center 预留：Store ID `9PJL59KBHTXC`，
商店链接 https://apps.microsoft.com/detail/9PJL59KBHTXC ，PFN `haigle.devdatapod_k6hce14p5cevr`。

已验证：`cargo build --release -p ddp-app` 通过，`ddp-cli --selftest` **118 passed, 0 failed**，
`makepri` + `makeappx` 打包成功（42 个文件，SHA256 block map）。

## 上架前你还要自己做的 4 件事（agent 无法代劳）

1. **开发者账号**：从 https://storedeveloper.microsoft.com/ 注册（新流程个人/公司均免费，需身份验证）。
2. **占位应用名**：Partner Center → New product → MSIX → Check availability → Reserve。
3. **隐私政策 URL**：已用 `docs/` 里的 GitHub Pages 站点托管（自定义域名），公开地址是
   `https://www.haigle.cn/devdatapod/privacy.html`，填进 Partner Center 的 Privacy policy URL。
   改政策时只改 `listing/privacy-policy.md`，再跑 `powershell -File docs\build-site.ps1`。
4. **身份值**：在 Partner Center → Product management → View app identity details 拿到
   Name / Publisher，传给 `build-msix.ps1` 重新出包。

然后把文案、截图、包填进 Partner Center，点 Submit for certification（最多 3 个工作日）。

## 哪些该提交、哪些不该提交

**应该提交**（源码和无法自动重建的资产）：

- 所有脚本：`store/msix/*.ps1`、`store/screenshots/*.ps1`、`docs/build-site.ps1`
- 所有文档/文案：`store/README.md`、`CHECKLIST.md`、`store/listing/*.md`、`docs/*.md`
- `store/msix/Package.appxmanifest`（模板）
- `store/screenshots/*.png`（真实截图，手工挑选过，重新抓取依赖交互环境）
- `docs/index.html`、`docs/privacy.html`、`docs/assets/*`（Pages 发布内容）
- 代码改动：`crates/ddp-core/src/paths.rs`、`.gitignore`

**已 gitignore，不要提交**：

- `store/msix/Assets/`、`store/assets/` — 由 `make-assets.ps1` 从 `logo.ico` 重建
- `store/msix/staging/`、`store/screenshots/demo-root/` — 打包暂存与几百 MB 的演示组件副本
- `dist/`（含 `.msix`）、`target/`、运行期 `data/`、`logs/`、`WWW/`、`Extensions/`

已经写进 `.gitignore`；`git status` 里只会看到应该提交的那些。

## 几个必须知道的坑

- **MSIX 安装目录只读**：已修改 `crates/ddp-core/src/paths.rs`，打包运行时（`WindowsApps` 路径下）
  自动把 `data/`/`logs/`/`WWW/`/`Extensions/` 放到 `%LOCALAPPDATA%\devdatapod`。
  不要回退这个改动，否则应用一启动就会因无法写日志/配置而失败。
- **MSIX 的 AppData 重定向**：清单已声明 `unvirtualizedResources`（Win10 2004+），商店版直接写入真实的
  `%LOCALAPPDATA%\devdatapod`，与 exe 安装版一致；未声明时 Windows 会重定向到
  `%LOCALAPPDATA%\Packages\<包名>\LocalCache\Local\devdatapod`（老系统或未声明时自动回退到该私有目录，不影响运行）。
- **WebView2**：Dioxus 用系统 WebView2；Windows 11 预装，Windows 10 1809+ 多数已装。
  如果目标机器没装，需先装 Evergreen Runtime。在 System requirements 里如实写明。
- **端口**：服务默认端口 80/3306/6379 可能被本机其他程序占用；面板会写日志并冻结冲突分配，
  这不是 bug。截图/演示时不用装任何服务也能展示界面。
- **组件下载**：软件管理里的组件来自各开源项目官方来源，需联网。这是用户主动触发的，
  认证说明里已解释，避免被误判为"下载可执行代码"。
- **截图必须是真实 PNG 且显示当前版本**：`screenshots/` 里的图由 `capture.ps1` 从真实应用截取，
  不要改成 AI 生成图；商店政策 10.1 要求准确反映产品。
- **商店签名**：MSIX 不需要自己买代码签名证书，微软在发布时重新签名。
  本地 sideload 测试才需要自签证书。

## 本地验证清单

```
[ok] release 构建 + 118 项自检
[ok] 全套图标 + 商店图生成（PNG，真实格式）
[ok] makepri / makeappx 出包成功
[ok] 真实界面截图 4 张（1440x900，≥1366x768）
[ ] Windows App Certification Kit 跑通（appcertui.exe，需在有 UI 的机器上手动运行）
[ ] 干净机器安装/启动/退出/卸载验证
[ ] Partner Center 提交并认证通过
```
