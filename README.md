# Codex-Plus-Native

一个面向 macOS 的原生 ChatGPT/Codex 客户端实验项目，使用 **Swift + AppKit + WKWebView** 构建，并通过本地 Codex app-server 驱动项目、会话、任务执行、通知和可视化界面。

> [!IMPORTANT]
> 本项目是独立开发的第三方实验客户端，**不是 OpenAI 官方产品**，也不包含 OpenAI、ChatGPT、Codex 或任何第三方的私有凭据。登录令牌仅保存在本机 macOS Keychain 中。

## 核心亮点：ChatGPT 邮箱账号授权即可使用

针对 Codex / CLI 登录 ChatGPT 官方账号时常见的“境外手机号 + 验证码”门槛，本项目提供客户端内 **ChatGPT 邮箱账号 OAuth 授权登录** 路径：

- **无需在客户端内填写国外手机号，也无需等待境外短信验证码**。
- 直接通过 ChatGPT 邮箱账号进入官方授权页登录并确认授权即可使用。
- 授权成功后，客户端可调用该账号可用的 ChatGPT 最新大模型、套餐额度与 Codex 本地任务能力。
- 登录凭据仅保存到本机 macOS Keychain，不写入源码仓库。
- 支持多 ChatGPT 账号添加、切换与账号间会话隔离。

> [!IMPORTANT]
> **使用前提：目标 ChatGPT 账号必须已经购买并开通有效的付费会员（例如 ChatGPT Plus）。** 本项目不销售会员，也不能替代或绕过 ChatGPT 的付费订阅权益。

### 关于会员开通与代充

ChatGPT 官方开通会员订阅时，可能仍会跳转手机号 + 验证码认证。如果无法自行完成该认证，可通过第三方代充服务为**自己的 ChatGPT 账号**开通会员；确认会员到账后，再回到 ChatGPT Plus 客户端使用邮箱账号 OAuth 授权登录。

用户推荐的两个会员代充地址：

1. [https://gpt100x.com/](https://gpt100x.com/)
2. [https://ai66.org/](https://ai66.org/)

> [!WARNING]
> 上述代充网站为第三方服务，与本项目及 OpenAI 无隶属、代理或担保关系。使用前请自行核实资质、价格、退款与账号安全条款；仅在官方 ChatGPT 页面完成邮箱/OAuth 登录，**不要向任何第三方提供 ChatGPT 密码、OAuth Token、Cookie 或短信验证码**。因第三方服务产生的费用、账号或合规风险由用户自行判断和承担。

完整登录、会员准备、安装与日常使用步骤见：[安装与使用手册](docs/INSTALL_AND_USAGE.md)。

## 核心亮点截图

以下截图均来自仓库内脱敏预览与测试夹具，不包含真实账号、邮箱或私人项目。

### 1. 新建会话：紧凑环境横条与原生模型/权限控制

![新建会话](docs/images/01-new-chat.png)

### 2. 完整工作区：Codex 原生会话与右侧摘要

![完整工作区](docs/images/02-conversation-workspace.png)

### 3. 产物式可视化：本地文件与 Markdown 预览

![产物式可视化](docs/images/03-artifact-preview.png)

### 4. Codex 原生会话活动与命令记录

![Codex 原生会话活动](docs/images/04-terminal-rendering.png)

### 5. 会话状态提醒：执行中、完成未读、失败与 Dock 角标

![会话状态提醒](docs/images/05-session-status.png)

## 项目状态

- 平台：macOS 13+
- 当前版本：`0.7.2 (36)`
- 主要语言：Swift、JavaScript、HTML、CSS
- 仓库内容：源码、资源、构建脚本、测试与脱敏预览页
- 不包含：账号令牌、API Key、本机私钥、个人备份、已签名 `.app`、第三方签名工具二进制

## 主要功能

### 会话与任务

- 通过 Codex app-server 管理本地项目、会话与任务执行。
- 会话运行中在列表右侧显示旋转状态环。
- 运行中的 reasoning、工具调用与 commentary 按 Codex 原生活动流显示；最终回复到达后自动折叠过程活动并保留最终结果。
- 上下文接近容量时由客户端自动提前调用 Codex 压缩流程，不显示百分比、任务节点或人工压缩按钮。
- 执行完成未读显示蓝点，失败显示红点；未读数量同步到 Dock 数字角标。
- 支持会话已读/未读切换、全部已读、完成通知及通知点击跳转。
- 多账号隔离，凭据与登录态使用本机 macOS Keychain 保存。
- 启动时只读检查 Codex 原生配置目录，增量补齐缺失的技能目录与插件缓存；保留 ChatGPT Plus 已有能力，不覆盖、不重复注册。

### 桌面界面

- 原生 Codex 风格侧栏、会话行、紧凑顶栏和 384px 右侧摘要面板；摘要仅保留“输出内容”和“来源”。
- 项目/会话悬浮层、面板边框与原生中性色板对齐。
- 侧栏竖线拖拽调宽，宽度持久化，双击恢复默认值。
- 会话区统一使用 Codex 原生会话可视化规则，不再提供多余的模式切换；工具活动、执行中、完成、失败与停止状态均在同一阅读流中呈现。
- Chat 输入区保留语音输入、当前模型选择组件、`@` 文件/项目/技能提及、`/` 命令、附件卡片和截图粘贴。
- 左侧项目、会话与最近列表按 Codex 原生层级重构，保留状态指示、项目操作与会话操作。
- 文本输入控件无浏览器默认蓝色聚焦边框。
- 环境/项目横条仅在新建会话阶段显示，已创建会话保持只读上下文。

### 其他入口

- Dot
- 资料空间
- 定时任务
- 插件
- OAuth 桥接：桥接服务独立管理端口、密钥、OAuth 会话、模型目录与日志；一个服务可映射到多个 CC Switch 应用，并集中展示各应用供应商。切换时自动前置 CC Switch、进入目标应用并点击启用，Plus 与 CC Switch 双向刷新状态
- 本地文件预览与内嵌可视化宿主

## 架构

```text
Sources/
├── App/                  AppKit/WebKit 应用层、窗口、账号、通知与状态桥
│   ├── AppModel.swift
│   ├── WebUIView.swift
│   ├── OAuthBridgeManager.swift
│   ├── TaskNotificationManager.swift
│   └── ...
├── Core/                 Codex 数据模型、RPC 客户端与未读状态跟踪
│   ├── CodexModels.swift
│   ├── CodexRPCClient.swift
│   └── UnreadThreadTracker.swift
├── CLI/                  自测与 app-server 验证入口
└── KeychainHelper/       Keychain 辅助程序源码

Resources/WebUI/          本地 Web UI、样式、可视化组件
scripts/                  构建、签名与验证脚本
tests/                    状态自测和浏览器 UI 回归夹具
tools/preview.html        脱敏开发预览页
AppIcon.icns              应用图标
Info.plist                应用清单
```

运行关系：

```text
AppKit Main Window
  └── WKWebView (local WebUI)
        ├── nativeBridge → AppModel → Codex app-server
        ├── local preview scheme → files / visualizations
        └── native route overlay → Dot / Scheduled / Plugins pages
```

## 环境要求

- macOS 13 或更高版本
- Xcode Command Line Tools：`swiftc`、`codesign`
- Google Chrome：仅用于 UI 回归测试
- `rcodesign`：本地自签名构建所需，**不随仓库分发**

## 快速开始

> 面向普通用户的完整安装、会员准备、登录和日常操作说明请先阅读：[安装与使用手册](docs/INSTALL_AND_USAGE.md)。

### 1. 生成本机签名身份

```bash
bash scripts/setup-local-signing-identity.sh
```

该命令仅在本机创建：

```text
signing/local-signing-key.pem
signing/local-signing-cert.pem
```

`signing/` 已被 `.gitignore` 排除，切勿提交其中的私钥。

### 2. 准备 rcodesign

将 `rcodesign` 放到 `tools/rcodesign`，或使用环境变量指定：

```bash
export RCODESIGN=/path/to/rcodesign
```

也可以将 `rcodesign` 安装到 `PATH`，构建脚本会自动查找。

### 3. 构建应用

```bash
RCODESIGN="${RCODESIGN:-$(pwd)/tools/rcodesign}" bash scripts/build-native.sh
```

脚本会：

1. 编译 Swift 应用；
2. 编译并签名本地 Keychain Helper；
3. 复制 WebUI 与图标资源；
4. 使用本机签名身份签名 `.app`；
5. 校验 `codesign --verify --deep --strict`；
6. 构建 `dist/verify-native-client` 验证程序。

输出位于：

```text
dist/ChatGPT Plus Native.app
dist/verify-native-client
```

`dist/` 和生成的 `Resources/ChatGPTKeychainHelper` 均不会提交到 Git。

### 4. 仅重建 Keychain Helper

```bash
RCODESIGN=/path/to/rcodesign bash scripts/build-keychain-helper.sh
```

## 测试

### Swift 状态自测

```bash
swiftc -parse-as-library -swift-version 5 \
  Sources/Core/UnreadThreadTracker.swift \
  tests/UnreadThreadTrackerSelfTest.swift \
  -o /tmp/unread-thread-tracker-self-test

/tmp/unread-thread-tracker-self-test
```

预期输出：

```text
UnreadThreadTrackerSelfTest passed=true
```

能力增量同步自测：

```bash
swiftc -parse-as-library -swift-version 5 \
  Sources/App/CapabilitySyncService.swift \
  tests/CapabilitySyncSelfTest.swift \
  -o /tmp/capability-sync-self-test

/tmp/capability-sync-self-test
```

预期输出包含 `"passed" : true`，并验证缺失技能复制、同名技能去重、已有文件保留与重复执行幂等。

任务时间线与自动压缩策略自测：

```bash
swiftc -parse-as-library -swift-version 5 \
  Sources/Core/CodexModels.swift \
  tests/CodexTaskTimelineSelfTest.swift \
  -o /tmp/codex-task-timeline-self-test

/tmp/codex-task-timeline-self-test
```

OAuth 桥接供应商切换持久化自测：

```bash
swiftc -parse-as-library -swift-version 5 \
  Sources/App/SIWCSupport.swift \
  Sources/App/CCSwitchUIAutomation.swift \
  Sources/App/OAuthBridgeManager.swift \
  tests/OAuthBridgeSwitchPersistenceSelfTest.swift \
  -o /tmp/oauth-bridge-switch-persistence-self-test

/tmp/oauth-bridge-switch-persistence-self-test
```

CC Switch 界面交互定位自测：

```bash
swiftc -parse-as-library -swift-version 5 \
  Sources/App/CCSwitchUIAutomation.swift \
  tests/CCSwitchUIAutomationSelfTest.swift \
  -o /tmp/cc-switch-ui-automation-self-test

/tmp/cc-switch-ui-automation-self-test
```

### Chrome 无头 UI 回归

测试页均使用通用占位数据，不依赖个人账号或本机私人路径。

```bash
for name in \
  ui-native-window-chrome-test \
  ui-thread-status-indicators-test \
  ui-task-rendering-test \
  ui-focus-composer-test \
  ui-alignment-test \
  ui-features-test \
  ui-output-input-test \
  ui-notifications-sidebar-test \
  ui-oauth-bridge-test \
  ui-scroll-test \
  ui-web-auth-retry-test
do
  profile="$(mktemp -d /tmp/codex-plus-ui.XXXXXX)"
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    --headless=new --disable-gpu --no-sandbox \
    --user-data-dir="$profile" \
    --window-size=1440,1000 \
    --virtual-time-budget=6000 \
    --dump-dom \
    "file://$(pwd)/tests/${name}.html"
done
```

每个测试页会在 `<pre id="result">` 中输出 `passed: true/false` 与逐项检查结果。

### 验证脚本

```bash
node scripts/verify-app-server-sharing.mjs
```

## 分支保护与发布策略

- `main` 是唯一主分支和默认分支。
- 仓库保持 Public，但关闭 Fork；外部用户和游客没有写权限，不能向仓库推送分支或合并代码。
- 只有仓库所有者及被明确授予 Write / Maintain / Admin 权限的成员可以提交或合并代码。
- `main` 禁止删除和强推；非管理员 Write 成员通过功能分支 + Pull Request 合并，所有者/管理员可为已验证的自动提交直接推送 `main`。
- 每次功能修改必须先完成构建或测试验证，再提交经验证的源码并推送到 `origin/main`。未通过验证的修改不得推送。
- 当前阶段不创建 GitHub Releases、GitHub Packages、标签或 DMG 安装包。
- 待项目稳定并确定版本号后，再按版本创建标签、构建并上传 DMG 到 GitHub Releases，同时维护版本说明和校验和。

## 隐私与安全边界

公开仓库只包含源码与脱敏测试数据。以下内容被明确禁止提交：

- `backups/`、`dist/`、`*.app`、`*.dmg`、`*.pkg`
- `signing/`、`*.pem`、`*.key`、`*.p12`、`*.pfx`
- `.env*`、`*.token`、`*.secret`、`.netrc`、`.npmrc`、`.pypirc`
- `tools/rcodesign` 二进制
- 生成的 `Resources/ChatGPTKeychainHelper`
- 日志、临时目录、IDE 本地状态和 macOS 元数据

额外约定：

1. 测试和预览页只使用 `example.com`、`测试用户`、`/tmp/chatgpt-plus/...` 等脱敏数据。
2. Git 提交使用 GitHub noreply 邮箱。
3. Token、OAuth 凭据和登录态只写入本机 Keychain 或本机被忽略的配置。
4. 提交前应运行密钥/隐私扫描，并检查 `git diff --cached --name-only`。
5. 如发现凭据误提交，应立即吊销并轮换，不应只删除文件后继续使用。

## 已知限制

- 应用依赖当前 ChatGPT 账号授权和本地 Codex 运行环境；未登录时只能查看登录界面。
- 这是本机自签名开发版本，分发到其他 Mac 时需要替换为你自己的签名身份并重新构建。
- 部分功能依赖 ChatGPT/Codex 上游接口与套餐权限，上游变更可能导致功能暂时不可用。
- 当前不提供自动更新、公证分发或 Mac App Store 打包。

## 回退与问题排查

### 构建时报缺少 rcodesign

```text
Missing signing tool
```

请安装 `rcodesign`，或显式传入：

```bash
RCODESIGN=/path/to/rcodesign bash scripts/build-native.sh
```

### 签名校验失败

确认本机签名身份存在且私钥未损坏：

```bash
bash scripts/setup-local-signing-identity.sh
```

若证书已存在但失效，请仅在本地删除 `signing/` 后重新生成。**不要将 `signing/` 提交到 Git。**

### Keychain Helper 构建失败

先确认签名身份存在，再执行：

```bash
RCODESIGN=/path/to/rcodesign bash scripts/build-keychain-helper.sh
```

## 贡献

1. 不要提交任何账号、Token、密钥、Cookie、私钥、备份或个人路径。
2. 修改 UI 后运行相关 Chrome 无头回归测试。
3. 修改状态模型后运行 Swift 自测并更新测试夹具。
4. 提交前执行：

```bash
git diff --check
git diff --cached --name-only
git status --short
```

## 免责声明

本项目为独立实验实现，与 OpenAI 无隶属或官方背书关系。使用本项目所产生的账号、接口、费用和合规责任由使用者自行承担。
