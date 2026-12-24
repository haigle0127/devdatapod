# Partner Center 中文界面提交指南（2.1.1 更新）

本指南按 **Partner Center 中文界面**（https://partner.microsoft.com/）编写，括号内附英文原名以便对照。
本次是从已上架的 **2.1.0 更新到 2.1.1**，核心改动：

- 商店版声明 `unvirtualizedResources` 能力：数据直接写入真实的 `%LOCALAPPDATA%\devdatapod`，不再重定向到 `Packages\<包名>\LocalCache`。
- 规范安装目录与数据目录，优化 WebView2 缓存管理。

> 注意：本次新增了受限能力 `unvirtualizedResources`，**必须在「提交选项」的「受限的功能」里填写它的使用理由**（见第 3.3 节），否则容易因未解释受限能力被驳回。

---

## 1. 本地生成 2.1.1 安装包

在仓库根目录执行：

```powershell
# 1. 构建 release + 118 项自检 + 生成 exe 安装包
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build.ps1 -Release
# 产物：dist\DevDataPod-v2.1.1-Windows.exe

# 2. 生成商店 MSIX 包（自动读取 store\msix\identity.json 里的真实商店身份，版本号自动取 Cargo.toml 的 2.1.1.0）
powershell -NoProfile -ExecutionPolicy Bypass -File store\msix\build-msix.ps1 -SkipBuild -SkipSelftest
# 产物：dist\msix\DevDataPod-v2.1.1.0-haigle.devdatapod.msix
```

> 不要加 `-SkipBuild -SkipSelftest` 如果你还没跑过第 1 步；直接运行 `powershell -File store\msix\build-msix.ps1` 会完整构建并自检。

---

## 2. 创建 2.1.1 新提交

1. 打开 https://partner.microsoft.com/ ，使用开发者账号登录。
2. 在顶部或左侧工作区点击 **「应用和游戏」**（Apps and games）。
3. 在应用列表中点击 **`devdatapod`**（Store ID：`9PJL59KBHTXC`），进入 **「应用程序概述」**（App overview）。
4. 在 **「产品发布」**（Product release）区域，点击 **「开始提交」**（Start submission）。
   - 系统会生成一份草稿状态的 2.1.1 提交，自动沿用 2.1.0 的大部分设置。
5. 建议先核对左侧 **「产品管理」→「产品标识」**（Product identity），确认与 `store/msix/identity.json` 一致：
   - **包/标识/名称**：`haigle.devdatapod`
   - **包/标识/发布者**：`CN=CE76042B-33B2-40ED-97C6-ACCBCB007D33`
   - **包/标识/发布者显示名称**：`haigle`

---

## 3. 逐项填写 / 检查（按提交草稿的选项卡）

每改完一个页面，记得点页面底部的 **「保存」** 或 **「保存草稿」**。

### 3.1 「程序包」（Packages）—— 必改

1. 点击 **「程序包」** 选项卡。
2. 如果列表里还有旧的 **2.1.0.0** 包，先点该包右侧的 **「删除」**（Remove）。
3. 点击 **「浏览」** / **「上传」**，选择：
   `dist\msix\DevDataPod-v2.1.1.0-haigle.devdatapod.msix`
4. 等待上传和验证完成，确认版本显示为 **2.1.1.0**，且没有红色错误提示。
5. 点击 **「保存」**。

> 不需要自己买代码签名证书：本地生成的 `.msix` 无需签名即可上传，审核通过后微软会自动用微软证书重新签名。

### 3.2 「Microsoft Store 一览」（Store listings）—— 更新“新增功能”

分别维护 **中文(中国)**（语言列表里显示为「中文(中国)」）和 **英语(美国)** 两种语言，更新 **「此版本的新增功能」**（`#releaseNotes`）。先点 **「Store 一览」→「管理语言」** 检查 **英语(美国)** 状态：若显示 **「已删除」**，点该行 **「添加」** 恢复并 **「保存」**。若恢复后英文一览为空白表单，需按 `en-US.md` 补齐描述、`shortDescription`、8 条 `feature-*` 和至少 1 张桌面截图（可传 `store/screenshots/01-home.png` 至 `04-settings.png`），否则「Store 一览」会一直显示「未完成」。

1. 点击 **「Microsoft Store 一览」**，先选择 **「简体中文(中国)」**：
   - **产品名称**：`devdatapod`（保持不变，不要加营销词）
   - **此版本的新增功能**：粘贴 `zh-CN.md` 中「此版本的新增功能」正文：
     ```
     v2.1.1：规范安装与数据目录。配置、日志、下载的组件和网站文件统一保存在「本地应用数据\devdatapod」目录，方便查找和备份；优化界面缓存管理，升级后不再产生多余的缓存文件夹。
     ```
   - 点击 **「保存」**。
2. 再切换到 **「英语(美国)」**（English (United States)）：
   - **此版本的新增功能**：粘贴 `en-US.md` 中 "What's new in this version" 正文：
     ```
     v2.1.1: Standardized install and data directories. Settings, logs, downloaded components, and site files now live directly in `%LOCALAPPDATA%\devdatapod` for easier backup, and the WebView2 cache is consolidated so upgrades no longer leave extra cache folders behind.
     ```
   - 点击 **「保存」**。

### 3.3 「提交选项」（Submission options）—— 必填受限能力理由（每项 ≤500 字符）

1. 点击 **「提交选项」**。
2. 「发布暂缓选项」保持 **「在此提交通过认证后立即予以发布」**。
3. 在 **「受限的功能」** 区域（这里才是受限能力审批看的位置），除了已沿用的 `runFullTrust` 说明外，填写新增的 **`unvirtualizedResources` 为何需要使用** 输入框（`maxlength=500`，超长会报错不保存）：

```
devdatapod manages local services (nginx, MySQL, Redis, PHP) that store configs, logs, databases, and site files in %LOCALAPPDATA%\devdatapod. unvirtualizedResources disables AppData redirection so the panel and its child service processes share the real %LOCALAPPDATA%\devdatapod folder instead of Packages\<PFN>\LocalCache, keeping data paths consistent and making backups easy.
```

4. 点击 **「保存」**。保存后概述页的「提交选项」不再显示「未完成」（显示「未更改」或「已更新」均属正常）。产品级「其他测试信息」页的认证说明文本框默认为空，非必填。

### 3.4 「属性」与「年龄分级」（通常沿用 2.1.0，无需重填）

如果后台提示某页“不完整”或你想顺手核对，参考下表：

| 中文选项卡 | 关键字段 | 应填内容 |
|---|---|---|
| **属性** | **类别** | **开发人员工具**（无此项则选 **高效工作**） |
| | **隐私策略 URL** | `https://www.haigle.cn/devdatapod/privacy.html` |
| | **网站** | `https://github.com/haigle0127/devdatapod` |
| | **系统要求** | Windows 10 2004 (build 19041) 或更高（`unvirtualizedResources` 需要 2004+；低版本会自动回退私有目录）；需 WebView2 运行时（Win11 预装） |
| **年龄分级** | 问卷 | 全员（Everyone）；无用户生成内容、无社交、无成人内容 |

---

## 4. 「定价和可用性」（Pricing and availability）—— 收费 / 免费 两套填法

> **收费前的必备条件**：如果选择收费，必须先在 Partner Center 右上角 **「设置」（齿轮图标）→「账户设置」→「付款和税务」**（Payout and tax）中填写**收款银行账户**和**税务信息**（个人开发者需填写并提交 **W-8BEN** 税务表格）。未完成收款和税务配置，付费应用无法发布或无法收到款项。

### 方案 A：收费填法（付费下载）

| 中文字段 | 填法 / 选项 | 说明 |
|---|---|---|
| **市场** | 所有可能的市场 | 默认即可，全球 240+ 国家/地区按价格层自动换算当地货币 |
| **受众** | 公共受众 | 所有人可见并可购买 |
| **可发现性** | 使此产品在 Microsoft Store 中可用且可发现 | 正常上架、可被搜索到 |
| **计划** | 发布：**尽快**；停止购置：**从不** | 审核通过后立即开售 |
| **基价** | 点 **「显示选项」** → 选择一个**价格层**（最低 **$0.99** 起，如 **$1.99**、**$2.99**、**$4.99**） | 选完点 **「查看每个市场的价格」** 核对人民币（CNY）等当地售价；也可针对特定市场单独覆盖价格 |
| **免费试用** | **没接试用校验代码就选「无免费试用」**；已接入 Store 试用 API 可选 **「有时限」→「7 天」/「15 天」** | 仅选“有时限”而不在代码里校验试用期，用户到期后仍能免费用完整功能 |
| **销售定价**（可选） | 首发不填；做限时促销时点 **「显示选项」→「新建销售」** 设置折扣（如按百分比 20% off） | 用于节假日打折活动 |
| **组织授权**（可选） | 不勾选 | 面向企业批量授权时才勾选 |

> **提示**：商店付费下载默认走微软商务系统，非游戏类应用微软抽成约 **15%**（开发者实收约 85%）。如果商店版改为付费，官网和 README 里“免费开源”的表述建议同步区分清楚（如：GitHub 自行构建免费，商店版付费下载）。

### 方案 B：免费填法（免费下载）

| 中文字段 | 填法 / 选项 | 说明 |
|---|---|---|
| **市场** | 所有可能的市场 | 默认即可 |
| **受众** | 公共受众 | 所有人可用 |
| **可发现性** | 使此产品在 Microsoft Store 中可用且可发现 | 正常上架、可被搜索到 |
| **计划** | 发布：**尽快**；停止购置：**从不** | 审核通过后立即上架 |
| **基价** | **免费**（Free） | 无需选择价格层 |
| **免费试用** | **无免费试用** | 免费应用无试用概念 |
| **销售定价** | 不填 | 免费应用不可设置 |
| **组织授权** | 不勾选 | 保持默认即可 |

无论选哪种方案，填完后都点击页面底部的 **「保存」**。

---

## 5. 提交认证

1. 所有选项卡都显示已完成（无“不完整”红色标记）后，回到 **「应用程序概述」**（或直接点页面底部的 **「提交认证」** / **「提交以供认证」**，Submit for certification）。
2. 确认提交。
3. 认证通常 **最多 3 个工作日**，可在 **「应用程序概述」→「产品发布」** 中查看状态；若被驳回，邮件和后台会写明具体原因，修改后重新提交即可。

---

## 6. 提交前本地自检（强烈建议）

1. 运行 **Windows App 认证工具包**：`C:\Program Files (x86)\Windows Kits\10\App Certification Kit\appcertui.exe`，选择 `dist\msix\DevDataPod-v2.1.1.0-haigle.devdatapod.msix` 跑一遍。
2. 确认商店更新推送后，启动应用并检查数据是否直接写到了真实目录：
   `C:\Users\<你的用户名>\AppData\Local\devdatapod`（不再生成到 `Packages\haigle.devdatapod_k6hce14p5cevr\LocalCache`）。
