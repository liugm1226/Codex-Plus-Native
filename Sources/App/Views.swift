import AppKit
import SwiftUI

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        HSplitView {
            SidebarView(model: model)
                .frame(minWidth: 300, idealWidth: 340, maxWidth: 460)
            DetailPane(model: model)
                .frame(minWidth: 620)
        }
        .frame(minWidth: 980, minHeight: 660)
        .sheet(item: $model.approvalPrompt) { prompt in
            ApprovalSheet(
                prompt: prompt,
                onAllow: { model.resolveApproval(accept: true) },
                onDeny: { model.resolveApproval(accept: false) }
            )
        }
    }
}

private struct SidebarView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack")
                        .font(.system(size: 17, weight: .semibold))
                    Text("ChatGPT Plus")
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Circle()
                        .fill(statusColor)
                        .frame(width: 9, height: 9)
                        .help(model.statusText)
                }

                HStack(spacing: 8) {
                    Button {
                        model.refreshThreads()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .help("刷新会话")
                    .disabled(!model.isAuthenticated || model.isConnecting || model.isRefreshing)

                    Button {
                        model.createThread()
                    } label: {
                        Label("新建会话", systemImage: "plus")
                    }
                    .controlSize(.small)
                    .disabled(!model.isAuthenticated || model.isConnecting)

                    Button {
                        model.createProject()
                    } label: {
                        Label("新建项目", systemImage: "folder.badge.plus")
                    }
                    .controlSize(.small)
                    .disabled(!model.isAuthenticated || model.isConnecting)

                    Spacer()

                    Button {
                        model.showCapabilities()
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .help("Skills / Plugins / MCP")
                    .disabled(!model.isAuthenticated || model.isConnecting)

                    if model.isRefreshing {
                        ProgressView()
                            .controlSize(.small)
                    }
                }
            }
            .padding(14)

            Divider()

            if model.threadGroups.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray")
                        .font(.system(size: 26))
                        .foregroundStyle(.secondary)
                    Text(sidebarEmptyTitle)
                        .foregroundStyle(.secondary)
                    if model.isAuthenticated && !model.isConnecting && model.threads.isEmpty {
                        Text("可点击“新建会话”选择本机项目目录")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        ForEach(model.threadGroups) { group in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    Image(systemName: group.isProject ? "folder.fill" : "folder")
                                        .font(.caption)
                                    Text(group.title)
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(1)
                                    Spacer()
                                    if group.isProject {
                                        Text("\(group.threads.count)")
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .foregroundStyle(group.projectID == model.selectedProjectID ? Color.accentColor : .secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .fill(group.projectID == model.selectedProjectID ? Color.accentColor.opacity(0.12) : Color.clear)
                                )
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if let projectID = group.projectID,
                                       let project = model.projects.first(where: { $0.id == projectID }) {
                                        model.selectProject(project)
                                    }
                                }
                                .contextMenu {
                                    if let projectID = group.projectID,
                                       let project = model.projects.first(where: { $0.id == projectID }) {
                                        Button("重命名项目") {
                                            model.renameProject(project)
                                        }
                                        Button("添加文件夹…") {
                                            model.addRoot(to: project)
                                        }
                                        if project.roots.count > 1 {
                                            Menu("设为主目录") {
                                                ForEach(project.roots, id: \.self) { root in
                                                    Button(root) {
                                                        model.setPrimaryRoot(project: project, path: root)
                                                    }
                                                }
                                            }
                                        }
                                        Divider()
                                        Button("删除项目", role: .destructive) {
                                            model.deleteProject(project)
                                        }
                                    }
                                }

                                if group.isProject, let root = group.roots.first {
                                    Text(root)
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                        .padding(.horizontal, 8)
                                        .help(group.roots.joined(separator: "\n"))
                                }

                                ForEach(group.threads) { thread in
                                    ThreadRow(
                                        thread: thread,
                                        selected: model.selectedThreadID == thread.id
                                    ) {
                                        model.selectThread(thread)
                                    }
                                }

                                if group.isProject && group.threads.isEmpty {
                                    Text("暂无会话，点击“新建会话”")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 10)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 3) {
                Text(model.statusText)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
                if model.isAuthenticated, !model.authEmail.isEmpty {
                    Text(model.authEmail)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .textSelection(.enabled)
                }
                Text(model.authStatusText)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text("CODEX_HOME: \(model.codexHome)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .textSelection(.enabled)
                    .help(model.codexHome)
                Text("App-server: \(URL(fileURLWithPath: model.codexBinary).lastPathComponent)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .help(model.codexBinary)
                Text("SQLite: \(model.projectDatabasePath)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
                    .textSelection(.enabled)
                    .help(model.projectDatabasePath)
                if model.isAuthenticated {
                    Button("退出 ChatGPT 登录") {
                        model.signOut()
                    }
                    .buttonStyle(.link)
                    .font(.caption)
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .background(Color(nsColor: .controlBackgroundColor))
        .sheet(isPresented: $model.isCapabilitiesPresented) {
            CapabilitiesView(model: model)
        }
    }

    private var statusColor: Color {
        if !model.isAuthenticated { return .orange }
        if model.isConnecting { return .orange }
        if model.statusText.contains("失败") || model.statusText.contains("退出") { return .red }
        if model.statusText.contains("已连接") || model.statusText.contains("已创建") { return .green }
        return model.threads.isEmpty ? .gray : .blue
    }

    private var sidebarEmptyTitle: String {
        if !model.isAuthenticated { return "请先使用 ChatGPT 账号登录" }
        if model.isConnecting { return "正在连接 ChatGPT Plus 本地运行时..." }
        return "暂无本地项目或会话"
    }
}

private struct ThreadRow: View {
    let thread: CodexThreadSummary
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(thread.displayTitle)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                if !thread.displayPreview.isEmpty {
                    Text(thread.displayPreview)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 6) {
                    if let cwd = thread.cwd, !cwd.isEmpty {
                        Text(URL(fileURLWithPath: cwd).lastPathComponent)
                            .lineLimit(1)
                    } else {
                        Text(thread.shortID)
                    }
                    Spacer()
                    if let timestamp = thread.updatedAt ?? thread.createdAt {
                        Text(formatTimestamp(timestamp))
                    }
                }
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(selected ? Color.accentColor.opacity(0.18) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(selected ? Color.accentColor.opacity(0.45) : Color.clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct DetailPane: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            if let errorMessage = model.errorMessage {
                BannerView(
                    text: errorMessage,
                    systemImage: "exclamationmark.triangle.fill",
                    color: .red,
                    onDismiss: model.dismissError
                )
            }
            if let infoMessage = model.infoMessage {
                BannerView(
                    text: infoMessage,
                    systemImage: "info.circle.fill",
                    color: .blue,
                    onDismiss: model.dismissInfo
                )
            }

            if !model.isAuthenticated {
                SignInView(model: model)
            } else if let thread = model.selectedThread {
                ThreadHeaderView(thread: thread, model: model)
                Divider()
                MessageList(model: model)
                Divider()
                ComposerView(model: model)
            } else {
                EmptyDetailView(model: model)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

private struct SignInView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "person.crop.circle.badge.checkmark")
                .font(.system(size: 48))
                .foregroundStyle(Color.accentColor)
            Text("使用 ChatGPT 账号登录")
                .font(.title2.weight(.semibold))
            Text("使用已购买 ChatGPT Plus 的账号登录。凭据只保存在本机 macOS 钥匙串中；登录后通过官方 OAuth 授权，把 ChatGPT 套餐额度用于本地项目和会话。")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 560)

            VStack(alignment: .leading, spacing: 8) {
                Label("使用官方 Sign in with ChatGPT（PKCE + loopback 回调）", systemImage: "checkmark.shield")
                Label("不依赖 `~/.codex`，使用独立 CODEX_HOME", systemImage: "folder")
                Label("本地项目和会话仍由当前设备执行", systemImage: "laptopcomputer")
                Label("若账号安全策略要求额外验证，仍需在官方授权页完成", systemImage: "exclamationmark.circle")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: 560, alignment: .leading)

            Button {
                model.signIn()
            } label: {
                HStack(spacing: 8) {
                    if model.isSigningIn {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Text(model.isSigningIn ? "等待浏览器完成授权..." : "Continue with ChatGPT")
                        .font(.system(size: 14, weight: .semibold))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .disabled(model.isSigningIn)

            if model.isSigningIn {
                Button("取消登录") {
                    model.cancelSignIn()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Text(model.authStatusText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct BannerView: View {
    let text: String
    let systemImage: String
    let color: Color
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(color)
            Text(text)
                .font(.caption)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.08))
        .overlay(alignment: .bottom) {
            Divider()
        }
    }
}

private struct ThreadHeaderView: View {
    let thread: CodexThreadSummary
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(thread.displayTitle)
                    .font(.system(size: 17, weight: .semibold))
                    .lineLimit(1)
                Spacer()
                Text(headerBadgeText)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(headerBadgeColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(headerBadgeColor.opacity(0.12))
                    )
            }

            HStack(spacing: 8) {
                Image(systemName: "folder")
                    .foregroundStyle(.secondary)
                Text(thread.cwd ?? thread.shortID)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .textSelection(.enabled)
                Spacer()
                if let cwd = thread.cwd, !cwd.isEmpty {
                    Button("打开目录") {
                        NSWorkspace.shared.open(URL(fileURLWithPath: cwd, isDirectory: true))
                    }
                    .controlSize(.small)
                }
            }

            Text(model.selectedThreadStateLabel)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var headerBadgeText: String {
        if model.isBusy { return "执行中" }
        if model.isActiveThreadReady { return "本地会话" }
        if model.isLoadingThread { return "加载中" }
        return "未激活"
    }

    private var headerBadgeColor: Color {
        if model.isBusy { return .orange }
        if model.isActiveThreadReady { return .green }
        return .gray
    }
}

private struct MessageList: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Group {
            if model.isLoadingThread {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("正在读取会话历史...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if model.messages.isEmpty && !model.isBusy {
                VStack(spacing: 8) {
                    Image(systemName: "bubble.left.and.bubble.right")
                        .font(.system(size: 24))
                        .foregroundStyle(.tertiary)
                    Text(model.isActiveThreadReady ? "当前会话还没有消息" : "正在准备本地会话...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(model.messages) { message in
                            MessageBubble(message: message)
                        }
                        if model.isBusy {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .controlSize(.small)
                                Text("ChatGPT Plus 正在处理...")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if message.role == .user { Spacer(minLength: 90) }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(message.role == .user ? "你" : "Codex")
                        .font(.caption.weight(.semibold))
                    if message.isStreaming {
                        ProgressView()
                            .controlSize(.mini)
                    }
                }
                .foregroundStyle(.secondary)
                Text(message.text.isEmpty ? " " : message.text)
                    .font(.system(size: 13))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(message.role == .user ? Color.accentColor.opacity(0.18) : Color(nsColor: .controlBackgroundColor))
            )
            if message.role != .user { Spacer(minLength: 90) }
        }
    }
}

private struct ComposerView: View {
    @ObservedObject var model: AppModel

    private var modelSelection: Binding<String> {
        Binding(
            get: { model.selectedModelSlug ?? model.models.first?.slug ?? "" },
            set: { model.selectedModelSlug = $0 }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("模型")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if model.models.isEmpty {
                    Text(model.isRefreshingModels ? "正在加载模型..." : "模型列表未加载")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    Picker("模型", selection: modelSelection) {
                        ForEach(model.models) { item in
                            Text(item.displayName).tag(item.slug)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: 300)
                }
                Button {
                    model.refreshModels()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("刷新 ChatGPT 模型列表")
                .disabled(model.isRefreshingModels)
                if model.isRefreshingModels {
                    ProgressView()
                        .controlSize(.small)
                }
                Spacer()
                Text("使用 ChatGPT 套餐额度")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ZStack(alignment: .topLeading) {
                TextEditor(text: $model.composerText)
                    .font(.system(size: 13))
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 72, maxHeight: 130)
                    .disabled(!model.isActiveThreadReady || model.isBusy)
                    .opacity(model.isActiveThreadReady ? 1 : 0.65)
                    .padding(5)

                if model.composerText.isEmpty {
                    Text(model.isActiveThreadReady ? "输入消息，使用所选 ChatGPT 模型在当前项目中执行..." : "正在准备本地会话...")
                        .font(.system(size: 13))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                }
            }
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
            )

            HStack {
                Text(model.isActiveThreadReady ? "本地会话已就绪 · 当前模型：\(model.selectedModelDisplayName)" : "等待本地会话激活")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("发送") {
                    model.sendMessage()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!model.canSend)
                .keyboardShortcut(.return, modifiers: [.command])
            }
        }
        .padding(14)
    }
}

private struct EmptyDetailView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "terminal")
                .font(.system(size: 38))
                .foregroundStyle(.secondary)
            Text("ChatGPT Plus 原生客户端")
                .font(.title3.weight(.semibold))
            Text("使用当前 ChatGPT 账号的 Plus 套餐额度连接独立本地运行时。本地项目、SQLite、会话、Skills、Plugins、MCP 均位于此客户端专属 CODEX_HOME，不依赖 ~/.codex。")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 560)
            HStack(spacing: 18) {
                Label("\(model.projects.count) 个项目", systemImage: "folder")
                Label("\(model.threads.count) 个会话", systemImage: "bubble.left.and.bubble.right")
                Label("\(model.skills.count) 个 Skills", systemImage: "sparkles")
                Label("\(model.mcpServers.count) 个 MCP", systemImage: "point.3.connected.trianglepath.dotted")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            Text("当前模型：\(model.selectedModelDisplayName)")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Button("新建项目") {
                    model.createProject()
                }
                Button("刷新会话") {
                    model.refreshThreads()
                }
                .disabled(model.isConnecting || model.isRefreshing)
                Button("新建会话") {
                    model.createThread()
                }
                .buttonStyle(.borderedProminent)
                .disabled(model.isConnecting)
                Button("能力管理") {
                    model.showCapabilities()
                }
            }
        }
        .padding(36)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct CapabilitiesView: View {
    @ObservedObject var model: AppModel
    @State private var selectedTab = 0
    @State private var actionMessage: String?
    @State private var actionError: String?
    @State private var pluginName = ""
    @State private var pluginMarketplacePath = ""
    @State private var pluginRemoteMarketplace = ""
    @State private var marketplaceSource = ""
    @State private var mcpName = ""
    @State private var mcpCommand = ""
    @State private var mcpArguments = ""
    @State private var mcpEnvironment = ""
    @State private var mcpURL = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("能力管理")
                    .font(.title2.weight(.semibold))
                Spacer()
                if model.isRefreshingCapabilities {
                    ProgressView()
                        .controlSize(.small)
                }
                Button("刷新") {
                    model.refreshCapabilities()
                }
                Button("关闭") {
                    model.isCapabilitiesPresented = false
                }
            }

            Picker("能力类型", selection: $selectedTab) {
                Text("Skills (\(model.skills.count))").tag(0)
                Text("Plugins (\(model.plugins.count))").tag(1)
                Text("MCP (\(model.mcpServers.count))").tag(2)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if let error = model.capabilitiesError, !error.isEmpty {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .textSelection(.enabled)
            }
            if let actionError {
                Text(actionError)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .textSelection(.enabled)
            }
            if let actionMessage {
                Text(actionMessage)
                    .font(.caption)
                    .foregroundStyle(.green)
                    .textSelection(.enabled)
            }

            Group {
                switch selectedTab {
                case 0:
                    skillsTab
                case 1:
                    pluginsTab
                default:
                    mcpTab
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(18)
        .frame(width: 860, height: 640)
        .onAppear {
            model.refreshCapabilities()
        }
    }

    private var skillsTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("来自专属 CODEX_HOME 与当前项目目录的 Skills")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("打开 Skills 目录") {
                    model.openSkillsDirectory()
                }
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    if model.skills.isEmpty {
                        ContentUnavailableView("暂无 Skills", systemImage: "sparkles", description: Text("将 Skills 放入专属 CODEX_HOME/skills 或项目 .agents/skills 目录后刷新。"))
                    } else {
                        ForEach(model.skills) { skill in
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(skill.name)
                                            .font(.system(size: 13, weight: .semibold))
                                        Text(skill.scope)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 1)
                                            .background(Capsule().fill(Color.secondary.opacity(0.12)))
                                        if let pluginId = skill.pluginId, !pluginId.isEmpty {
                                            Text(pluginId)
                                                .font(.caption2)
                                                .foregroundStyle(.tertiary)
                                                .lineLimit(1)
                                        }
                                    }
                                    if !skill.description.isEmpty {
                                        Text(skill.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                    Text(skill.path)
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer()
                                Button(skill.enabled ? "停用" : "启用") {
                                    model.toggleSkill(skill)
                                }
                                .controlSize(.small)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(nsColor: .controlBackgroundColor)))
                        }
                    }
                }
            }
        }
    }

    private var pluginsTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("当前客户端专属 CODEX_HOME 中的插件")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("同步安装状态") {
                    model.reconcilePlugins()
                }
                Button("打开插件目录") {
                    model.openPluginsDirectory()
                }
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    if model.plugins.isEmpty {
                        ContentUnavailableView("暂无插件", systemImage: "puzzlepiece.extension", description: Text("可通过下方 Marketplace 信息为这个独立客户端安装插件。"))
                    } else {
                        ForEach(model.plugins) { plugin in
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(plugin.name)
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("\(plugin.marketplace) · \(plugin.sourceType) \(plugin.sourceValue)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 3) {
                                    Text(plugin.installed ? "已安装" : "未安装")
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(plugin.installed ? .green : .secondary)
                                    Text(plugin.enabled ? "已启用" : "未启用")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(nsColor: .controlBackgroundColor)))
                        }
                    }
                }
            }
            .frame(maxHeight: 330)

            Divider()
            Text("安装插件")
                .font(.headline)
            HStack(spacing: 8) {
                TextField("插件名称", text: $pluginName)
                TextField("Marketplace 本地路径（可选）", text: $pluginMarketplacePath)
                TextField("远程 Marketplace 名称（可选）", text: $pluginRemoteMarketplace)
                Button("安装") {
                    installPlugin()
                }
                .disabled(pluginName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            HStack(spacing: 8) {
                TextField("Marketplace Git URL 或本地路径", text: $marketplaceSource)
                Button("添加 Marketplace") {
                    addMarketplace()
                }
                .disabled(marketplaceSource.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var mcpTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("MCP Server 状态与专属配置")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("重新加载 MCP") {
                    model.reloadMCPServers { error in
                        if let error { actionError = error.localizedDescription } else { actionMessage = "MCP 配置已重新加载" }
                    }
                }
                Button("打开 MCP 配置文件") {
                    model.openMCPConfigFile()
                }
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    if model.mcpServers.isEmpty {
                        ContentUnavailableView("暂无 MCP Server", systemImage: "point.3.connected.trianglepath.dotted", description: Text("可在下方添加 stdio 或 HTTP MCP Server。"))
                    } else {
                        ForEach(model.mcpServers) { server in
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(server.name)
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("运行状态：\(server.runtimeStatus) · 认证：\(server.authStatus) · 工具数：\(server.toolCount)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    if let error = server.toolsError, !error.isEmpty {
                                        Text(error)
                                            .font(.caption2)
                                            .foregroundStyle(.red)
                                            .lineLimit(2)
                                    }
                                }
                                Spacer()
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(nsColor: .controlBackgroundColor)))
                        }
                    }
                }
            }
            .frame(maxHeight: 250)

            Divider()
            Text("添加 MCP Server")
                .font(.headline)
            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 6) {
                GridRow {
                    Text("名称").font(.caption).foregroundStyle(.secondary)
                    TextField("my_mcp_server", text: $mcpName)
                    Text("HTTP URL").font(.caption).foregroundStyle(.secondary)
                    TextField("可选；留空则使用 stdio", text: $mcpURL)
                }
                GridRow {
                    Text("Command").font(.caption).foregroundStyle(.secondary)
                    TextField("stdio 可执行文件", text: $mcpCommand)
                    Text("").font(.caption)
                    Text("")
                }
            }
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("参数（每行一个）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $mcpArguments)
                        .font(.system(size: 11, design: .monospaced))
                        .frame(height: 64)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("环境变量（每行 KEY=VALUE）")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $mcpEnvironment)
                        .font(.system(size: 11, design: .monospaced))
                        .frame(height: 64)
                }
            }
            HStack {
                Spacer()
                Button("添加 MCP") {
                    addMCPServer()
                }
                .disabled(
                    mcpName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    (mcpCommand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                     mcpURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                )
            }
        }
    }

    private func installPlugin() {
        actionError = nil
        actionMessage = nil
        let name = pluginName.trimmingCharacters(in: .whitespacesAndNewlines)
        let marketplacePath = pluginMarketplacePath.trimmingCharacters(in: .whitespacesAndNewlines)
        let remoteMarketplace = pluginRemoteMarketplace.trimmingCharacters(in: .whitespacesAndNewlines)
        model.installPlugin(
            name: name,
            marketplacePath: marketplacePath.isEmpty ? nil : marketplacePath,
            remoteMarketplaceName: remoteMarketplace.isEmpty ? nil : remoteMarketplace
        ) { error in
            if let error {
                actionError = error.localizedDescription
            } else {
                actionMessage = "插件 \(name) 安装完成"
                pluginName = ""
                pluginMarketplacePath = ""
                pluginRemoteMarketplace = ""
            }
        }
    }

    private func addMarketplace() {
        actionError = nil
        actionMessage = nil
        let source = marketplaceSource.trimmingCharacters(in: .whitespacesAndNewlines)
        model.addMarketplace(source: source) { error in
            if let error {
                actionError = error.localizedDescription
            } else {
                actionMessage = "Marketplace 已添加到当前客户端"
                marketplaceSource = ""
            }
        }
    }

    private func addMCPServer() {
        actionError = nil
        actionMessage = nil
        let args = mcpArguments
            .split(whereSeparator: \.isNewline)
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var environment: [String: String] = [:]
        for line in mcpEnvironment.split(whereSeparator: \.isNewline) {
            let text = String(line)
            guard let index = text.firstIndex(of: "=") else { continue }
            let key = String(text[..<index]).trimmingCharacters(in: .whitespaces)
            let value = String(text[text.index(after: index)...]).trimmingCharacters(in: .whitespaces)
            if !key.isEmpty { environment[key] = value }
        }
        let name = mcpName.trimmingCharacters(in: .whitespacesAndNewlines)
        model.addMCPServer(
            name: name,
            command: mcpCommand.trimmingCharacters(in: .whitespacesAndNewlines),
            arguments: args,
            environment: environment,
            url: mcpURL.trimmingCharacters(in: .whitespacesAndNewlines)
        ) { error in
            if let error {
                actionError = error.localizedDescription
            } else {
                actionMessage = "MCP Server \(name) 已写入专属配置并重载"
                mcpName = ""
                mcpCommand = ""
                mcpArguments = ""
                mcpEnvironment = ""
                mcpURL = ""
            }
        }
    }
}

private struct ApprovalSheet: View {
    let prompt: ApprovalPrompt
    let onAllow: () -> Void
    let onDeny: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "exclamationmark.shield")
                    .font(.title2)
                Text(prompt.title)
                    .font(.title3.weight(.semibold))
                Spacer()
            }
            ScrollView {
                Text(prompt.details)
                    .font(.system(size: 12, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
            )
            HStack {
                Spacer()
                Button("拒绝") { onDeny() }
                    .keyboardShortcut(.escape, modifiers: [])
                Button("允许一次") { onAllow() }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.return, modifiers: [])
            }
        }
        .padding(20)
        .frame(width: 580, height: 360)
    }
}

private func formatTimestamp(_ timestamp: Int) -> String {
    let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
    let formatter = DateFormatter()
    formatter.dateFormat = "MM-dd HH:mm"
    return formatter.string(from: date)
}
