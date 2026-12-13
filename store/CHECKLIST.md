# 微软商店上架清单（按顺序做）

## A. 已备好的材料（本仓库 `store/`）

- [x] MSIX 清单模板 + 全套图标（`store/msix/`）
- [x] 一键打包脚本 `store/msix/build-msix.ps1`（release 构建 + 118 自检 + MakePri + MakeAppx）
- [x] 真实界面截图 4 张（`store/screenshots/`，均 ≥1366×768 PNG）
- [x] 300×300 应用磁贴图 + 1920×1080 推广图（`store/assets/`）
- [x] 中英文商店文案（`store/listing/zh-CN.md`、`en-US.md`）
- [x] 隐私政策模板（`store/listing/privacy-policy.md`）
- [x] Partner Center 逐字段填写指南 + 认证说明（`store/listing/submission-fields.md`）
- [x] MSIX 只读目录适配（`crates/ddp-core/src/paths.rs`）

## B. 你需要做的（账号与身份）

- [ ] 从 https://storedeveloper.microsoft.com/ 注册开发者账号（新流程免费；个人需证件+自拍，公司需工作账号/企业验证）
- [ ] Partner Center → Apps and games → New product → **MSIX** → Check availability → **Reserve product name**（建议 `devdatapod`，若被占用换一个唯一名）
- [ ] Product management → **View app identity details**，记下 **Name** 与 **Publisher**（大小写与标点严格敏感）
- [x] 隐私政策邮箱已改为你的（`store/listing/privacy-policy.md`）
- [ ] 仓库 Settings → Pages → Source = `main` / `/docs`，确认 `https://haigle0127.github.io/devdatapod/privacy.html` 能打开
- [ ] 决定账号类型：个人（你自己的名字）/ 公司（组织名，需额外验证）；账号类型不能互转

## C. 出包与本地验证

- [ ] `powershell -File store\msix\build-msix.ps1 -PackageName '<真实>' -Publisher '<真实>' -PublisherDisplayName '<真实>'`
- [ ] 确认 `dist\msix\*.msix` 生成且大小合理（约几 MB）
- [ ] 运行 **Windows App Certification Kit**：`C:\Program Files (x86)\Windows Kits\10\App Certification Kit\appcertui.exe`，选该 MSIX 跑完整测试并保存报告
- [ ] 干净机器/虚拟机：安装 → 启动 → 切换四个页面 → 托盘退出 → 卸载；确认 `%LOCALAPPDATA%\devdatapod` 行为正常
- [ ] 确认 WebView2 运行时存在（Windows 11 自带；Windows 10 需预装 Evergreen Runtime）

## D. Partner Center 填写

- [ ] Pricing and availability：市场 / 受众 / 可发现性 / 发布日期 / 价格（建议 Free）
- [ ] Properties：Category = Developer tools（或 Productivity）→ **Privacy policy URL** → Website → 联系方式
- [ ] Store listings（zh-CN 与 en-US 都填）：名称、完整描述、功能要点、关键词、新功能
- [ ] Screenshots：上传 `01-home.png` ~ `04-settings.png`（每语言都要传；至少 1 张，推荐 4 张；每张说明 ≤200 字符）
- [ ] Store logos：上传 `store/assets/AppTile-300.png`（可选 SuperHero 图）
- [ ] Age ratings：按问卷填，预期 Everyone / 全员
- [ ] Packages：上传 C 步生成的 `.msix`（**不要用 LocalTest 身份的包**）
- [ ] Submission options：粘贴 `submission-fields.md` 里的英文 **Notes to certification**
- [ ] 每节点 Save，确认无 Incomplete → **Submit for certification**

## E. 提交后

- [ ] 认证最多 3 个工作日；查看邮件与 Partner Center 通知
- [ ] 若失败：按反馈修改→重新出包→重新提交
- [ ] 通过后设置发布/逐步推送；后续版本保持 **同一个 Name / Publisher**，只递增 Version
- [ ] 每次发新版：改 Cargo.toml 版本号 → 重新出包 → WACK → 上传 → 写 What's new
