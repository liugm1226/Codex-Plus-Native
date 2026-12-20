# Codex-Plus-Native

ChatGPT Plus 是一个面向 macOS 的原生客户端实验项目，使用 Swift/AppKit 与 WKWebView 承载界面，并通过 Codex app-server 连接本地会话、项目和运行时能力。

> 本项目是独立开发的客户端实现，不代表 OpenAI 官方产品，也不包含任何 OpenAI、ChatGPT 或 Codex 的私有凭据。

## 功能概览

- 多账号登录态管理，凭据仅保存在本机 macOS Keychain。
- 本地项目与会话列表、会话运行状态、未读/已读与 Dock 数字角标。
- 定位原生 Codex 风格的侧栏、会话行、紧凑顶栏和右侧摘要面板。
- 保留“产物式可视化”与“终端渲染”两种对话展示模式。
- 支持会话完成通知、通知点击跳转、侧栏拖拽调宽。
- 支持本地文件预览、内嵌可视化、Dot、定时任务和插件页面入口。

## 环境要求

- macOS 13 或更高版本
- Xcode Command Line Tools（`swiftc`、`codesign`）
- Google Chrome（仅用于 UI 回归测试）
- `rcodesign`（用于本地自签名构建；不随仓库分发）

## 本地构建

```bash
# 1. 生成本机专用自签名证书（仅保存在被 .gitignore 排除的 signing/ 目录）
bash scripts/setup-local-signing-identity.sh

# 2. 提供 rcodesign；可使用系统命令，也可用 RCODESIGN 指向可执行文件
RCODESIGN=/path/to/rcodesign bash scripts/build-native.sh
```

构建输出位于 `dist/`，该目录不会提交到 Git。

## 测试

```bash
# 状态跟踪自测
swiftc -parse-as-library -swift-version 5 Sources/Core/UnreadThreadTracker.swift tests/UnreadThreadTrackerSelfTest.swift -o /tmp/unread-thread-tracker-self-test
/tmp/unread-thread-tracker-self-test

# UI 回归示例（每次使用独立 user-data-dir 避免污染浏览器配置）
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --no-sandbox \
  --user-data-dir="$(mktemp -d /tmp/codex-plus-ui.XXXXXX)" \
  --window-size=1440,1000 --virtual-time-budget=6000 --dump-dom \
  "file://$PWD/tests/ui-native-window-chrome-test.html"
```

## 目录结构

```text
Sources/App/          AppKit/WebKit 应用层
Sources/Core/         Codex 模型、RPC 客户端与状态跟踪
Sources/KeychainHelper/  Keychain Helper 源码
Resources/WebUI/      本地 Web UI、样式与可视化组件
scripts/              构建和本地签名脚本
tests/                状态自测与 UI 回归夹具
tools/preview.html    脱敏后的开发预览页
AppIcon.icns          应用图标资源
Info.plist            应用清单
```

## 安全边界

仓库不会提交以下内容：

- `backups/`、`dist/` 与任何已构建 `.app`
- `signing/`、`*.pem`、`*.key`、`*.p12` 等签名或私钥材料
- `.env`、令牌、密钥和其他本地凭据文件
- 生成的 `Resources/ChatGPTKeychainHelper` 二进制
- 本机 `tools/rcodesign` 二进制

登录凭据存放在 macOS Keychain 中；测试和预览数据均已脱敏为通用占位内容。
