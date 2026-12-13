# 隐私政策模板 / Privacy Policy template

> **必须托管在公开可访问的 URL**（例如 `https://haigle0127.github.io/devdatapod/privacy.html`
> 或仓库 GitHub Pages），然后把该 URL 填进 Partner Center 的 Privacy policy URL。
> 打包的 Win32 / Desktop Bridge 应用即使不收集个人信息，商店也要求提供隐私政策 URL。
> 下面是一份按 devdatapod 实际行为写的模板；发布前把联系邮箱和 URL 换成你自己的。

---

# devdatapod 隐私政策

最后更新：2026-12-12

devdatapod 是一个本地开发服务面板。我们尊重你的隐私：应用不需要账号，不包含遥测或广告 SDK，
也不会把你的项目文件上传到任何服务器。

## 我们访问或收集哪些信息

- **本机运行数据**：配置（`ports.json`、`services.json`、`sites.json`）、日志、站点目录与下载的组件，
  全部保存在你的电脑上（Microsoft Store 版本位于 `%LOCALAPPDATA%\devdatapod`；其他版本位于安装目录）。
  这些数据不会由我们上传或收集。
- **本机网络信息**：面板首页会显示操作系统、主机名、局域网 IP、内存等系统信息，仅用于本机展示，不发送出去。
- **网络访问**：
  - 面板与 nginx 等服务绑定 `127.0.0.1` 的端口，仅用于本机访问；
  - 当你在「软件管理」里主动下载组件，或检查更新时，应用会向组件的官方来源 / GitHub Releases 发起出站 HTTPS 请求；
  - 除上述情况外，应用不向第三方发送数据。
- **个人信息**：应用不要求提供姓名、邮箱、电话号码等个人信息，也不收集浏览行为或设备指纹。

## 信息如何使用

上述本机数据只用于：显示面板状态、保存你的配置、启停本地服务、渲染本地站点配置。
网络请求只用于你主动触发的组件下载与版本检查。我们不会用它做用户画像、广告或分析。

## 信息共享与第三方

我们不出售、不共享任何个人信息。组件下载会连接到各开源项目自己的官方发布站点
（如 nginx.org、MySQL / MariaDB、Redis、GitHub Releases 等）；这些站点的隐私政策由其运营方负责。
devdatapod 本身没有内嵌第三方统计或广告服务。

## 数据保留与删除

数据一直保留在你本机，直到你删除相应文件或卸载应用。Microsoft Store 版本可在
「设置 → 应用 → 已安装的应用」中卸载；如需彻底清理，可删除 `%LOCALAPPDATA%\devdatapod` 目录。

## 儿童隐私

本应用不是面向 13 岁以下儿童的 product，也不明知地收集儿童个人信息。

## 政策变更

如隐私政策有变更，我们会更新本页并修改"最后更新"日期。

## 联系我们

如有隐私相关问题，请联系：<991382548@qq.com>
项目地址：https://github.com/haigle0127/devdatapod

---

# Privacy Policy (English)

Last updated: 2026-12-12

devdatapod is a local development services panel. We respect your privacy: no account is
required, there is no telemetry or advertising SDK, and your project files are never uploaded.

## Information we access or collect

- **Local runtime data**: configuration (`ports.json`, `services.json`, `sites.json`), logs,
  site roots and downloaded components are stored on your PC (under `%LOCALAPPDATA%\devdatapod`
  for the Microsoft Store edition, or the install directory otherwise). We do not upload or
  collect this data.
- **Local system information**: the dashboard shows OS, host name, LAN IP and memory for local
  display only; it is never transmitted.
- **Network access**: panel services bind to 127.0.0.1 for local use only. Outbound HTTPS
  requests are made only when you explicitly download a component from its official source or
  check for updates (GitHub Releases).
- **Personal information**: the app does not ask for your name, email, phone number, or any
  other personal data, and does not collect browsing behavior or device fingerprints.

## How information is used

Local data is used only to show status, save your settings, start/stop local services and render
local site configuration. Network requests are used only for the downloads and update checks
you initiate. We do not use the data for profiling, advertising or analytics.

## Sharing and third parties

We do not sell or share personal information. Component downloads connect to the official
release sites of the respective open-source projects (e.g. nginx.org, MySQL, MariaDB, Redis,
GitHub Releases); their privacy practices are their own. devdatapod embeds no analytics or ads.

## Retention and deletion

Data remains on your machine until you delete the files or uninstall the app. For the Store
edition, uninstall from Settings > Apps > Installed apps; to remove all data, delete
`%LOCALAPPDATA%\devdatapod`.

## Children's privacy

This app is not directed at children under 13 and does not knowingly collect their data.

## Changes

We may update this page and revise the "Last updated" date.

## Contact

Privacy questions: <991382548@qq.com>
Project: https://github.com/haigle0127/devdatapod
