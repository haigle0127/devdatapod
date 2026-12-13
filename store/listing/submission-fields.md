# Partner Center 逐字段填写指南（MSIX 上架）

按下面顺序做完，每一节都要点 **Save**。全部显示完成（不是 Incomplete）后再点 **Submit for certification**。

## 0. 账号（上架前一次性）

1. 从 **https://storedeveloper.microsoft.com/** 开始（必须从这里进；直接进 Partner Center 是旧流程）。
2. 选 **Individual developer**（个人，用个人 Microsoft 账号）或 **Company account**（企业，可用 Microsoft Entra ID 工作账号）。
3. **当前新流程两种账号都免费注册**（旧的 $19 / $99 费用在新流程里已免除）；个人账号需要政府证件 + 自拍做身份验证。
4. 进入 Partner Center → **Apps and games** → **New product** → **MSIX** → 填名字 → **Check availability** → **Reserve product name**（可提前最多 3 个月占名）。

## 1. Pricing and availability

| 字段 | 建议值 |
|---|---|
| Markets | All possible markets（或按需要选中国等） |
| Audience | Public audience |
| Discoverability | Available and discoverable in the Microsoft Store |
| Schedule | Release: as soon as possible; Stop acquisition: never |
| Base price | Free（建议免费；如收费需填价格，微软抽成通常 15%） |
| Free trial / Sale / Organizational licensing | 不填 |

## 2. Properties

| 字段 | 建议值 |
|---|---|
| Category | **Developer tools**（若无此项选 **Productivity**） |
| Subcategory / Secondary category | 可不填 |
| Privacy policy URL | **必填**（打包的 Win32/Desktop Bridge 应用即使不收集个人信息也必须有）。填 `https://haigle0127.github.io/devdatapod/privacy.html`（仓库 Pages → `/docs`；内容来自 `privacy-policy.md`） |
| Website | `https://github.com/haigle0127/devdatapod` |
| Support contact info | 建议填一个邮箱（GitHub Issues 也可） |
| Contact details | 公司账号必填 |
| System requirements | OS: Windows 10 1809 (build 17763) 或更高；需 WebView2 运行时（Win11 预装）；组件下载需联网 |

## 3. Store listings（每种语言一份，zh-CN 与 en-US 都填）

| 字段 | 来源 |
|---|---|
| Product name | `devdatapod`（不要加营销词） |
| Description | `zh-CN.md` / `en-US.md` 的"完整描述" |
| What's new | 同文件"此版本新功能" |
| App features | 同文件"功能要点"，逐条粘贴，**不要自己加圆点** |
| Search terms / Keywords | 同文件"搜索关键词" |
| Screenshots | `store\screenshots\01-home.png` 至 `04-settings.png`（真实 PNG，均 ≥1366×768）。**至少 1 张，推荐 4 张**；每张说明 ≤200 字符；每种语言都要上传 |
| Store logos | `store\assets\AppTile-300.png`（300×300，强烈推荐）；可选 `SuperHero-1920x1080.png`（16:9，无文字） |
| Trailers / Supplemental fields / Copyright | 可选；Copyright 可填 `© 2026 devdatapod contributors` |

截图注意：关键内容放在图片上 2/3；不要在截图上再叠加 logo 或营销文字；不要用极亮/极暗底色。

## 4. Age ratings

如实填写问卷。本应用无用户生成内容、无社交、无成人内容，预期结果为 **Everyone / 全员**。
问卷里如果问"是否能访问互联网"，选是（组件下载与更新检查），并说明只用于下载官方组件。

## 5. Packages

上传 `dist\msix\DevDataPod-v2.1.0.0-<你的包名>.msix`。
**MSIX 不需要自己买代码签名证书**：验证通过后微软会用微软证书重新签名。
不要用本地测试身份（默认 `DevDataPod.LocalTest` / `CN=Local Test`）的包提交，必须换成 Partner Center 的身份值。

## 6. Submission options / Certification notes

把下面这段粘到 "Notes to certification"（英文）：

```
devdatapod is a local-only developer tool for starting and stopping nginx/MySQL/Redis on
127.0.0.1. runFullTrust is required because the app manages local service processes and uses
a Windows Job Object to kill orphaned services if the panel exits. internetClient is used
only for user-initiated downloads of components from their official sources and for update
checks; internetClientServer/privateNetworkClientServer are used to bind loopback ports for
local sites. No user data is collected or transmitted; no account or telemetry is present.
The Store edition keeps all writable state under %LOCALAPPDATA%\devdatapod.
```

## 7. 提交

点 **Submit for certification**。认证一般 **最多 3 个工作日**，包含安全、技术合规和内容合规检查。
失败会邮件通知具体原因；改完重新提交即可。

## 认证前本地自检（强烈建议）

1. 用真实身份重建包：`powershell -File store\msix\build-msix.ps1 -PackageName ... -Publisher ... -PublisherDisplayName ...`
2. 运行 **Windows App Certification Kit**：`C:\Program Files (x86)\Windows Kits\10\App Certification Kit\appcertui.exe`，选上面生成的 `.msix` 跑完整测试。
3. 在一台干净机器/虚拟机安装该 MSIX，确认能启动、页面能切换、托盘能退出、卸载干净。
   MSIX 需要本地测试证书时，用 `signtool` 或开发证书安装后再测；Store 上传包无需签名。
