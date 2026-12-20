# Codex-Plus-Native 安装与使用手册

本手册面向使用 ChatGPT Plus 客户端的普通用户，覆盖会员准备、邮箱 OAuth 登录、安装、界面操作、数据安全和故障排查。

> [!IMPORTANT]
> 本项目是独立第三方实验客户端，不是 OpenAI 官方产品。客户端本身不销售会员，也不能绕过 ChatGPT 付费权益或账号安全验证。

## 1. 先了解登录方式

Codex / CLI 在部分账号和地区登录 ChatGPT 官方账号时，会要求境外手机号并接收验证码。本客户端使用 **ChatGPT 邮箱账号 OAuth 授权登录**：

1. 客户端调用 ChatGPT 官方 OAuth 授权页。
2. 在浏览器里使用自己的 ChatGPT 邮箱账号登录。
3. 确认授权后返回客户端。
4. 客户端把凭据保存到本机 macOS Keychain，并启动本地 Codex 运行时。

该路径不需要在客户端内填写国外手机号或等待境外短信验证码，但**仍然要求目标 ChatGPT 账号已经拥有有效付费会员**（例如 ChatGPT Plus）；同时，账号本身仍须能通过 ChatGPT 官方邮箱登录流程完成身份验证。

### 1.1 会员是必要前提

使用前请确认：

- 目标 ChatGPT 账号可以正常登录 ChatGPT。
- 该账号已开通有效 ChatGPT Plus 会员，并显示可用套餐权益。
- 账号没有被 OpenAI 限制或封禁。
- 本机网络能够访问 ChatGPT 授权页和本地 Codex 服务。

本项目不提供会员账号，不生成会员资格，也不绕过 OpenAI 的订阅、计费或风控。

### 1.2 会员开通与第三方代充说明

ChatGPT 官方购买会员订阅时，可能同样会跳转手机号 + 验证码认证。如果无法自行完成该认证，可使用第三方代充服务为**自己的 ChatGPT 账号**开通会员；会员到账后再回到本客户端，通过邮箱账号 OAuth 授权登录。

用户推荐的两个会员代充地址：

1. [https://gpt100x.com/](https://gpt100x.com/)
2. [https://ai66.org/](https://ai66.org/)

> [!WARNING]
> 代充网站属于第三方服务，与本项目及 OpenAI 无隶属、代理、合作或担保关系。使用前请自行核实网站资质、价格、退款规则、账号安全与平台条款。不要向任何第三方提供 ChatGPT 密码、OAuth Token、Cookie、API Key 或短信验证码。第三方代充产生的费用、账号、隐私和合规风险由用户自行判断和承担。

## 2. 安装前准备

### 2.1 系统要求

- macOS 13 Ventura 或更高版本
- Xcode Command Line Tools
- `rcodesign`（本地自签名构建需要，不随仓库分发）
- 如需运行 UI 回归测试：Google Chrome

检查工具：

```bash
xcode-select -p
swiftc --version
git --version
```

如缺少 Xcode Command Line Tools：

```bash
xcode-select --install
```

### 2.2 获取源码

当前阶段不发布 DMG 或 GitHub Releases，请先从主分支构建：

```bash
git clone https://github.com/liugm1226/Codex-Plus-Native.git
cd Codex-Plus-Native
```

主分支为 `main`。只有仓库成员且具备 Write 及以上权限才能提交分支或合并代码；外部用户不能向仓库推送或合并代码。

### 2.3 准备本地签名身份

本项目不会把签名私钥提交到 GitHub。每台构建机器应在本地生成自己的签名身份：

```bash
bash scripts/setup-local-signing-identity.sh
```

生成位置：

```text
signing/local-signing-key.pem
signing/local-signing-cert.pem
```

`signing/` 已被 `.gitignore` 排除，切勿上传或分享。

### 2.4 准备 rcodesign

将 `rcodesign` 放到：

```text
tools/rcodesign
```

或设置环境变量：

```bash
export RCODESIGN=/path/to/rcodesign
```

如果 `rcodesign` 已在 `PATH` 中，构建脚本会自动查找。

## 3. 构建与启动

```bash
RCODESIGN="${RCODESIGN:-$(pwd)/tools/rcodesign}" bash scripts/build-native.sh
```

构建成功后输出：

```text
dist/ChatGPT Plus Native.app
dist/verify-native-client
```

安装到“应用程序”：

```bash
ditto "dist/ChatGPT Plus Native.app" "/Applications/ChatGPT Plus Native.app"
open "/Applications/ChatGPT Plus Native.app"
```

也可以打开 `dist/`，将 `ChatGPT Plus Native.app` 拖入“应用程序”。

### 3.1 首次启动提示

由于应用使用本机自签名证书，首次启动时 macOS 可能提示开发者无法验证：

1. 打开“系统设置 → 隐私与安全性”。
2. 在安全性区域找到被阻止的应用提示。
3. 选择“仍要打开”，或仅在本机信任自己生成的签名证书。
4. 再次启动应用。

不要在来源不明的安装包上绕过 Gatekeeper；这里仅适用于你自己从源码构建的应用。

## 4. 首次登录

1. 启动 ChatGPT Plus 客户端。
2. 点击“使用 ChatGPT 登录”。
3. 系统浏览器会打开 ChatGPT 官方 OAuth 授权页。
4. 使用自己的 ChatGPT 邮箱账号登录。
5. 确认授权并等待浏览器跳回本地回调地址。
6. 返回客户端，等待账号资料、套餐权益和模型列表加载完成。
7. 确认界面左下角显示当前 ChatGPT 账号和套餐信息。

登录后凭据保存在 macOS Keychain 中。重启客户端通常无需重新输入密码。

### 4.1 多账号

- 可在账号菜单中添加其他 ChatGPT 账号。
- 添加账号与切换账号支持隔离保存。
- 每个账号可拥有独立的本地运行目录、会话和未读状态。
- 切换账号前请等待当前账号正在执行的任务结束。

### 4.2 登录失败排查

#### 浏览器授权后客户端仍显示未登录

- 确认浏览器打开的是 ChatGPT 官方域名授权页。
- 检查本机网络和系统时间是否正常。
- 完全退出客户端后重新启动，再尝试一次登录。
- 检查 macOS 钥匙串中是否存在被阻止访问的本项目条目。

#### 提示没有套餐权限

- 使用浏览器登录同一个 ChatGPT 账号，确认会员状态已到账。
- 若刚完成会员开通或代充，请退出账号后重新授权，刷新套餐权益。
- 本项目不能为免费账号创建会员权益。

#### 出现账号失效或需要重新登录

- 在账号菜单中重新授权该 ChatGPT 账号。
- 不要在聊天、Issue 或截图中粘贴 Token、Cookie、API Key 或验证码。

## 5. 界面使用指南

### 5.1 左侧栏

- 顶部为产品、搜索与侧栏折叠控制。
- “新聊天”用于创建新会话。
- Dot、资料空间、定时任务、插件提供扩展入口。
- “项目”展示本地项目和项目会话。
- “最近”展示未归入当前项目分组的会话。
- 左右拖动侧栏右侧竖线可调整宽度；双击恢复默认宽度。

### 5.2 会话状态提醒

会话行右侧按状态显示：

| 状态 | 右侧提示 | 说明 |
| --- | --- | --- |
| 执行中 | 灰色旋转圆环 | 本地任务正在执行 |
| 执行完成未读 | 蓝色圆点 | 会话有新结果尚未查看 |
| 执行失败 | 红色圆点 | 最近一次执行失败 |
| 已读空闲 | 无提示 | 会话已读且当前空闲 |

未读会话数量还会同步显示在 Dock 图标红色数字角标。打开会话、手动标为已读或执行“全部标为已读”后角标会同步减少。

### 5.3 新建会话

新建会话页底部的输入框上方会显示环境/项目横条：

- “此计算机”：选择运行环境。
- 项目按钮：选择本轮会话所属项目或不使用项目。
- 横条只在新建会话阶段可修改；会话创建后该选择成为当前会话默认值，不再显示修改横条。

输入问题后按 Enter 发送；Shift+Enter 换行。

### 5.4 输入框工具

- `+`：添加本地附件或截图。
- 权限按钮：选择只读、请求批准或完全访问模式。
- 模型/推理强度：打开模型与推理强度面板。
- 麦克风：语音输入或实时语音对话。
- 发送按钮：发送消息；忙碌时可继续输入并加入队列。
- 支持 `@` 引用本地文件、`/` 调用内置斜杠命令。

### 5.5 两种对话渲染模式

会话顶栏保留两种模式：

#### 产物式可视化

适合查看：

- 文件变更
- 图片与截图
- 本地站点预览
- Markdown、表格与文档内容
- 生成产物列表

#### 终端渲染

适合查看：

- Codex CLI 风格命令活动
- 标准输出与错误输出
- 审查、计划、压缩、委派和工具调用
- 失败、中断与运行中状态

模式切换只影响显示，不改变会话数据。

### 5.6 右侧摘要面板

右侧面板提供：

- 会话摘要
- 上下文窗口与剩余比例
- 输出文件列表
- 任务节点时间线
- 压缩会话上下文入口

拖动摘要面板左缘可调整宽度；顶栏按钮可收起或展开面板。

### 5.7 通知与未读

在“设置 → 通知”中可以开关任务完成提示：

- 任务完成且不在当前会话前台查看时，显示 macOS 通知。
- 点击通知会激活客户端并打开对应会话。
- 未查看会话显示右侧蓝点并累计 Dock 数字角标。
- 首次使用时会请求 macOS 通知权限。

### 5.8 其他入口

- **Dot**：打开 Dot 对应的网页能力页面。
- **资料空间**：查看云端资料和生成文件。
- **定时任务**：管理计划任务。
- **插件**：查看和安装可用插件。
- **更多/设置**：账号、通知、语音、配置、快捷键、导入、归档、存储、Hooks、模型提供商、连接、代码审查和 Git 信息。

## 6. 数据与安全

### 6.1 凭据保存在哪里

- ChatGPT/OAuth 凭据保存在 macOS Keychain。
- 本地账号运行目录由客户端按账号隔离。
- 源码仓库不保存登录凭据。

### 6.2 不应分享的内容

不要向任何人或网站提供：

- ChatGPT 密码
- 短信验证码
- OAuth Token / Refresh Token
- 浏览器 Cookie
- API Key
- `~/.codex/auth.json`、Keychain 导出内容或本地 `signing/` 私钥

### 6.3 本地敏感目录

以下目录只用于本机构建和回退，不应提交 GitHub：

```text
backups/
dist/
signing/
Resources/ChatGPTKeychainHelper
tools/rcodesign
```

## 7. 更新客户端

当前阶段 `main` 为主分支，尚未发布 Releases/DMG。更新方式：

```bash
git pull --ff-only origin main
bash scripts/setup-local-signing-identity.sh
RCODESIGN="${RCODESIGN:-$(pwd)/tools/rcodesign}" bash scripts/build-native.sh
```

验证通过后重新覆盖本机应用即可。

后续项目稳定后，将按版本号构建并签名 DMG，上传到 GitHub Releases；届时可直接从 Releases 下载安装包并核对校验和。

## 8. 常见问题

### Q1：为什么客户端可以用邮箱登录，但购买会员仍可能要求手机号？

客户端登录使用的是 ChatGPT 邮箱账号 OAuth 授权；会员订阅属于计费流程，OpenAI 可能单独要求手机号验证。两者是不同环节。本项目只能简化客户端登录，不能替用户完成官方订阅计费认证。

### Q2：使用代充后还需要重新登录吗？

建议会员到账后退出当前账号并重新授权，以便刷新套餐类型和额度。只在自己的 ChatGPT 账号中开通会员，不要购买来源不明的共享账号。

### Q3：为什么看不到模型或无法发送消息？

依次检查：

1. 账号会员是否有效；
2. 是否已完成 OAuth 授权；
3. 本机网络能否访问授权服务；
4. 本地 Codex app-server 是否成功启动；
5. 当前模型是否对该账号开放。

### Q4：为什么 Dock 有数字但会话列表没有红号？

新版界面按 Codex 原生规则在会话行右侧显示蓝点，Dock 图标继续显示未读会话数量；这是预期行为。

### Q5：能否把项目打包发给朋友？

当前不发布 DMG。自行构建并分发时，应遵守第三方组件许可和 OpenAI 使用条款，不要分发包含个人凭据、签名私钥或本机账号数据的目录。

## 9. 获取帮助

提交问题前请先移除：

- 邮箱、姓名、手机号、账号 ID
- Token、Cookie、API Key、私钥
- 本机用户名和绝对路径
- 私密项目名、聊天内容和截图

仓库：https://github.com/liugm1226/Codex-Plus-Native
