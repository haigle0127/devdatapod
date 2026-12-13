# GitHub Pages 站点

这个目录是 GitHub Pages 的发布源，包含：

| 文件 | 用途 |
|---|---|
| `index.html` | 软件介绍首页（功能、截图、下载/源码链接） |
| `privacy.html` | 隐私政策（中英双语）— **Partner Center 的 Privacy policy URL 填这个页面** |
| `assets/logo.png`、`assets/screenshot-*.png` | 从 `store/` 复制来的站点图片，保证 Pages 独立可用 |
| `build-site.ps1` | 从 `store/listing/privacy-policy.md` 重新生成 `privacy.html` |

## 启用 GitHub Pages

1. 打开仓库 **Settings → Pages**。
2. **Build and deployment → Source** 选 **Deploy from a branch**。
3. Branch 选 `main`，文件夹选 **`/docs`**，点 Save。
4. 已配置自定义域名，正式地址是：
   - 首页：`https://www.haigle.cn/devdatapod/`
   - 隐私政策：`https://www.haigle.cn/devdatapod/privacy.html`
   
   （对应的 GitHub Pages 默认地址仍可用：`https://haigle0127.github.io/devdatapod/privacy.html`）

把第二个 URL 填进 Partner Center 的 **Privacy policy URL**（Properties 一节）。
如果改了仓库名或用户名，URL 要相应调整。

## 更新内容

- **隐私政策**：只编辑 `store/listing/privacy-policy.md`（单一真源），然后运行：

  ```powershell
  powershell -File docs\build-site.ps1
  ```

  生成 `docs/privacy.html`，提交即可。不要直接改 `privacy.html`，它会被覆盖。

- **首页文案/截图**：直接编辑 `docs/index.html`；换截图时把新 PNG 覆盖到 `docs/assets/`。

- **商店文案**在 `store/listing/zh-CN.md` / `en-US.md`，和这里的首页文案互不联动。

## 注意

- `.html` 和这里的 PNG 都应该提交到 git —— Pages 发布的就是仓库里的内容。
- `docs/build-site.ps1` 保持 ASCII（PowerShell 5.1 对无 BOM 的中文 `.ps1` 会按 GBK 解码）。
- 隐私政策里的联系邮箱目前是 `991382548@qq.com`（来自你编辑过的 md）。
