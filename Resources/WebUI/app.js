(() => {
  "use strict";

  const pathIcon = (body, size = 18, extra = "") =>
    `<svg class="${extra}" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">${body}</svg>`;

  const icons = {
    brand: pathIcon('<path d="M12 3.2 14 7l4.1.8-2.8 3.1.5 4.2-3.8-1.8-3.8 1.8.5-4.2L5.9 7.8 10 7l2-3.8Z"/><path d="M8.4 16.2c.8 1.7 2.2 2.5 3.6 2.5s2.8-.8 3.6-2.5"/>', 20),
    brandLarge: pathIcon('<path d="M12 3.2 14 7l4.1.8-2.8 3.1.5 4.2-3.8-1.8-3.8 1.8.5-4.2L5.9 7.8 10 7l2-3.8Z"/><path d="M8.4 16.2c.8 1.7 2.2 2.5 3.6 2.5s2.8-.8 3.6-2.5"/>', 30),
    hero: pathIcon('<path d="M6.6 17.2a4.2 4.2 0 0 1 .5-8.35A5.7 5.7 0 0 1 17.8 9.3a4 4 0 0 1 1.8 7.5"/><path d="m9.6 13.8 2.1 2.2 4.2-4.4"/><path d="M9.4 20h5.2"/>', 54),
    chevronDown: pathIcon('<path d="m6 9 6 6 6-6"/>', 13),
    chevronUp: pathIcon('<path d="m6 15 6-6 6 6"/>', 13),
    search: pathIcon('<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>', 18),
    panel: pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M9 4v16"/>', 18),
    compose: pathIcon('<path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z"/>', 18),
    dot: pathIcon('<path d="M7.2 17a4.1 4.1 0 0 1 .4-8.2A5.5 5.5 0 0 1 18 9.2a3.9 3.9 0 0 1 .2 7.8"/><circle cx="12" cy="14" r="1.2" fill="currentColor" stroke="none"/><path d="M12 11v-2"/>', 18),
    bolt: pathIcon('<path d="M13 2 4.5 13H11l-1 9 8.5-11H12l1-9Z"/>', 16),
    library: pathIcon('<path d="M3 8.5A2.5 2.5 0 0 1 5.5 6h4.2l2 2h6.8A2.5 2.5 0 0 1 21 10.5v7A2.5 2.5 0 0 1 18.5 20h-13A2.5 2.5 0 0 1 3 17.5Z"/>', 18),
    computer: pathIcon('<rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8"/><path d="M12 17v4"/>', 17),
    plugin: pathIcon('<path d="M8.5 3.5a2.5 2.5 0 0 1 2.5 2.5v1h2V6a2.5 2.5 0 1 1 2.5 2.5h1a2.5 2.5 0 0 1 0 5h-1a2.5 2.5 0 1 1-2.5 2.5v-1h-2v1A2.5 2.5 0 1 1 6 13.5H5a2.5 2.5 0 0 1 0-5h1A2.5 2.5 0 0 1 8.5 3.5Z"/>', 18),
    oauthBridge: pathIcon('<circle cx="5" cy="12" r="2.2"/><circle cx="19" cy="12" r="2.2"/><path d="M7.2 12h9.6"/><path d="M7.6 8.7h2.1a2.6 2.6 0 0 1 2.3 2.1"/><path d="M16.4 15.3h-2.1a2.6 2.6 0 0 1-2.3-2.1"/>', 18),
    more: pathIcon('<rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><rect x="14" y="14" width="6" height="6" rx="1"/>', 18),
    ellipsis: pathIcon('<circle cx="5" cy="12" r="1.3" fill="currentColor" stroke="none"/><circle cx="12" cy="12" r="1.3" fill="currentColor" stroke="none"/><circle cx="19" cy="12" r="1.3" fill="currentColor" stroke="none"/>', 16),
    sparkle: pathIcon('<path d="m12 3 1.7 5.3L19 10l-5.3 1.7L12 17l-1.7-5.3L5 10l5.3-1.7Z"/><path d="m19 15 .7 2.3L22 18l-2.3.7L19 21l-.7-2.3L16 18l2.3-.7Z"/>', 18),
    user: pathIcon('<circle cx="12" cy="8" r="4"/><path d="M4.5 20a7.5 7.5 0 0 1 15 0"/>', 18),
    help: pathIcon('<circle cx="12" cy="12" r="9"/><path d="M9.8 9a2.4 2.4 0 1 1 3.5 2.1c-.9.5-1.3 1-1.3 2.1"/><path d="M12 17h.01"/>', 18),
    logout: pathIcon('<path d="M10 5H5a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h5"/><path d="M14 8l4 4-4 4"/><path d="M8 12h10"/>', 18),
    chevronRight: pathIcon('<path d="m9 6 6 6-6 6"/>', 14),
    download: pathIcon('<path d="M12 3v12"/><path d="m7 10 5 5 5-5"/><path d="M5 21h14"/>', 18),
    keyboard: pathIcon('<rect x="3" y="6" width="18" height="12" rx="2"/><path d="M7 10h.01M11 10h.01M15 10h.01M18 10h.01M7 14h10"/>', 18),
    clipboard: pathIcon('<rect x="6" y="4" width="12" height="16" rx="2"/><path d="M9 4V3h6v1"/><path d="M9 9h6M9 13h6M9 17h4"/>', 18),
    sliders: pathIcon('<path d="M4 7h10"/><path d="M18 7h2"/><circle cx="16" cy="7" r="2"/><path d="M4 17h2"/><path d="M10 17h10"/><circle cx="8" cy="17" r="2"/><path d="M4 12h4"/><path d="M12 12h8"/><circle cx="10" cy="12" r="2"/>', 17),
    plus: pathIcon('<path d="M12 5v14"/><path d="M5 12h14"/>', 17),
    folder: pathIcon('<path d="M3 8.5A2.5 2.5 0 0 1 5.5 6h4.2l2 2h6.8A2.5 2.5 0 0 1 21 10.5v7A2.5 2.5 0 0 1 18.5 20h-13A2.5 2.5 0 0 1 3 17.5Z"/>', 17),
    folderPlus: pathIcon('<path d="M3 8.5A2.5 2.5 0 0 1 5.5 6h4.2l2 2h6.8A2.5 2.5 0 0 1 21 10.5v7A2.5 2.5 0 0 1 18.5 20h-13A2.5 2.5 0 0 1 3 17.5Z"/><path d="M12 12v5"/><path d="M9.5 14.5h5"/>', 17),
    chat: pathIcon('<path d="M20 12a7.5 7.5 0 0 1-11.2 6.6L4 20l1.4-4.4A7.5 7.5 0 1 1 20 12Z"/>', 17),
    settings: pathIcon('<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-2.8 2.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.6v.2h-4V21a1.7 1.7 0 0 0-1-1.6 1.7 1.7 0 0 0-1.9.3l-.1.1L4.2 17l.1-.1a1.7 1.7 0 0 0 .3-1.9A1.7 1.7 0 0 0 3 14H2.8v-4H3a1.7 1.7 0 0 0 1.6-1 1.7 1.7 0 0 0-.3-1.9L4.2 7l2.8-2.8.1.1a1.7 1.7 0 0 0 1.9.3A1.7 1.7 0 0 0 10 3V2.8h4V3a1.7 1.7 0 0 0 1 1.6 1.7 1.7 0 0 0 1.9-.3l.1-.1L19.8 7l-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.6 1h.2v4H21a1.7 1.7 0 0 0-1.6 1Z"/>', 18),
    cloud: pathIcon('<path d="M7 18a4.5 4.5 0 0 1 .5-8.98A6 6 0 0 1 19 10.2 3.9 3.9 0 0 1 18.2 18Z"/>', 17),
    copy: pathIcon('<rect x="8" y="8" width="11" height="11" rx="2"/><path d="M16 8V5a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h3"/>', 17),
    x: pathIcon('<path d="M6 6l12 12"/><path d="M18 6 6 18"/>', 16),
    refresh: pathIcon('<path d="M20 11a8 8 0 0 0-14.7-4L3 9"/><path d="M3 4v5h5"/><path d="M4 13a8 8 0 0 0 14.7 4L21 15"/><path d="M21 20v-5h-5"/>', 16),
    mic: pathIcon('<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0"/><path d="M12 17.5V21"/><path d="M8.5 21h7"/>', 17),
    waveform: pathIcon('<path d="M5 10v4"/><path d="M9 7v10"/><path d="M13 4v16"/><path d="M17 8v8"/><path d="M21 11v2"/>', 17),
    arrowUp: pathIcon('<path d="M12 19V5"/><path d="m5 12 7-7 7 7"/>', 17),
    alert: pathIcon('<path d="M12 3 2.7 19h18.6L12 3Z"/><path d="M12 9v4"/><path d="M12 16.5h.01"/>', 16),
    info: pathIcon('<circle cx="12" cy="12" r="9"/><path d="M12 11v5"/><path d="M12 8h.01"/>', 16),
    check: pathIcon('<path d="m5 12 4 4L19 6"/>', 16),
    send: pathIcon('<path d="M12 19V5"/><path d="m5 12 7-7 7 7"/>', 17),
    arrowRight: pathIcon('<path d="M5 12h14"/><path d="m13 6 6 6-6 6"/>', 16),
    pin: pathIcon('<path d="M12 17v5"/><path d="M9 10.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V7a1 1 0 0 1 1-1 2 2 0 0 0 0-4H8a2 2 0 0 0 0 4 1 1 0 0 1 1 1z"/>', 16),
    pinOff: pathIcon('<path d="M12 17v5"/><path d="M15 9.34V7a1 1 0 0 1 1-1 2 2 0 0 0 0-4H7.89"/><path d="M2 2l20 20"/><path d="M9 9v1.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V16a1 1 0 0 0 1 1h11"/>', 16),
    cloudSwap: pathIcon('<path d="M6.5 17a4 4 0 0 1 .5-7.97A5.5 5.5 0 0 1 17.4 10 3.6 3.6 0 0 1 18 17"/><path d="M8 20h8"/>', 30),
    panelRight: pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M15 4v16"/>', 18),
    terminal: pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="m7 9 3 3-3 3"/><path d="M12.5 15H17"/>', 18),
    file: pathIcon('<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v5h4"/><path d="M9 13h6M9 17h5"/>', 18),
    image: pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="8.5" cy="9" r="1.5"/><path d="m21 16-5-5-7 7-3-3-3 3"/>', 18),
    table: pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 10h18M9 4v16M15 4v16"/>', 18),
    video: pathIcon('<rect x="3" y="5" width="14" height="14" rx="2"/><path d="m17 10 4-2v8l-4-2"/>', 18),
    code: pathIcon('<path d="m8 8-4 4 4 4"/><path d="m16 8 4 4-4 4"/><path d="m14 5-4 14"/>', 18),
    codexMark: pathIcon('<circle cx="12" cy="12" r="8"/><path d="M9 10.5c.8-1.7 4.5-1.7 5.5.3.9 2-.8 4.6-2.7 4.6-1.5 0-2.8-.8-3.5-2"/>', 16),
    globe: pathIcon('<circle cx="12" cy="12" r="9"/><path d="M3 12h18"/><path d="M12 3c2.4 2.5 3.6 5.5 3.6 9s-1.2 6.5-3.6 9c-2.4-2.5-3.6-5.5-3.6-9S9.6 5.5 12 3Z"/>', 18),
    link: pathIcon('<path d="M10 13a5 5 0 0 0 7.1.1l2-2a5 5 0 0 0-7.1-7.1l-1.1 1.1"/><path d="M14 11a5 5 0 0 0-7.1-.1l-2 2a5 5 0 0 0 7.1 7.1l1.1-1.1"/>', 17),
    summaryList: pathIcon('<path d="M8 6h12M8 12h12M8 18h12"/><circle cx="4" cy="6" r="1" fill="currentColor" stroke="none"/><circle cx="4" cy="12" r="1" fill="currentColor" stroke="none"/><circle cx="4" cy="18" r="1" fill="currentColor" stroke="none"/>', 18),
  };

  function emptyState() {
    return {
      auth: {
        isAuthenticated: false,
        email: "",
        name: "",
        statusText: "未登录 ChatGPT",
        isSigningIn: false,
        isAddingAccount: false,
        isSwitchingAccount: false,
        hasChatGPTPlanUsage: false,
        planType: "",
        avatarUrl: "",
        avatarColorKey: "",
        accounts: [],
      },
      connection: {
        statusText: "正在连接本地运行时...",
        isConnecting: true,
        isRefreshing: false,
        isRefreshingModels: false,
        isLoadingThread: false,
        isBusy: false,
        isActiveThreadReady: false,
        selectedThreadStateLabel: "",
        codexHome: "",
        codexBinary: "",
        projectDatabasePath: "",
        selectedModelDisplayName: "未选择模型",
        selectedReasoningEffort: "",
        selectedServiceTier: "",
        usesDefaultModel: true,
        defaultWorkingDirectory: "",
        preventSleepWhileRunning: false,
        taskCompletionNotificationsEnabled: true,
        usesNativeChatGPTAuth: false,
        nativeAuthStatus: "",
      },
      permission: {
        mode: "ask",
        label: "请求批准",
        description: "可以修改当前工作区，执行命令或敏感操作前请求批准。",
        modes: [],
      },
      rateLimit: {
        available: false,
        remainingPercent: 100,
        usedPercent: 0,
        resetsAt: null,
        windowDurationMins: null,
        limitId: "",
        planType: "",
        updatedAt: null,
        error: "",
        isRefreshing: false,
        primary: null,
        secondary: null,
        creditsBalance: null,
        creditsHasCredits: false,
        creditsUnlimited: false,
        resetCreditsAvailableCount: null,
      },
      voice: {
        phase: "idle",
        statusText: "轻点麦克风开始语音对话",
        error: "",
        threadId: null,
        selected: "",
        voices: [],
        isRefreshingSettings: false,
        userTranscript: "",
        assistantTranscript: "",
        isPresented: false,
      },
      runtimes: [],
      config: {
        developerInstructions: "",
        isRefreshing: false,
        modelProvider: "openai",
      },
      models: [],
      modelProviders: [],
      canChangeDefaultModelProvider: false,
      selectedModelSlug: null,
      projects: [],
      pinnedProjectIDs: [],
      selectedProjectID: null,
      threads: [],
      unreadThreadIDs: [],
      unreadThreadCount: 0,
      threadGroups: [],
      selectedThreadID: null,
      selectedThread: null,
      conversationSummary: {},
      mentionFiles: [],
      isSearchingMentionFiles: false,
      messages: [],
      transcript: [],
      archivedThreads: [],
      archivedLoading: false,
      hooks: [],
      externalAgent: {
        items: [],
        connectors: [],
        isDetecting: false,
        isImporting: false,
        message: "",
        error: "",
      },
      git: {
        path: "",
        output: "",
        isRefreshing: false,
        error: "",
      },
      dot: {
        profileName: "",
        messages: [],
        error: "",
        isLoading: false,
        isSending: false,
        isLoaded: false,
        needsSetup: false,
      },
      threadSearch: {
        results: [],
        isSearching: false,
        error: "",
      },
      errorMessage: "",
      infoMessage: "",
      approvalPrompt: null,
      capabilities: {
        skills: [],
        plugins: [],
        mcpServers: [],
        apps: [],
        isRefreshing: false,
        error: "",
        isPresented: false,
      },
      oauthBridge: {
        loaded: false,
        refreshing: false,
        operation: "",
        error: "",
        services: [],
        ccSwitch: {
          running: false,
          proxyPort: 15721,
          currentProviderId: "",
          currentProviderName: "",
          totalRequests: 0,
          successRequests: 0,
          failedRequests: 0,
          lastError: "",
          statusError: "",
          appPath: "/Applications/CC Switch.app",
          databasePath: "",
        },
        apps: [],
        providers: [],
        log: null,
      },
    };
  }

  let state = emptyState();
  let composerDraft = "";
  let imeCompositionActive = false;
  let lastImeCompositionEndedAt = 0;
  let capTab = 0;
  let localModal = null;
  let projectMenu = null;
  let recentMenu = null;
  let modelMenu = null;
  let permissionMenu = null;
  let envMenu = null;
  let accountMenu = null;
  let threadMenu = null;
  let projectModal = null;
  let deleteProjectId = null;
  let renameThreadId = null;
  let renameThreadName = "";
  let deleteThreadId = null;
  let pluginUninstallId = null;
  let quotaLocked = false;
  let sidebarCollapsed = false;
  let sidebarWidth = 260;
  let sidebarResize = null;
  const SIDEBAR_DEFAULT_WIDTH = 260;
  const SIDEBAR_MIN_WIDTH = 220;
  const SIDEBAR_MAX_WIDTH = 420;
  let sidebarProjectCollapsed = false;
  let sidebarRecentCollapsed = false;
  let nativeRoute = null;
  let pendingLocalRouteAfterWebLogin = null;
  let nativeWebAuthSucceeded = false;
  let lastNativeRouteInset = "";
  let messageMenu = null;
  let diffModal = null;
  const nativeRouteFetchWaiters = new Map();
  let nativeRouteFetchSequence = 0;
  const localNativeRoutes = new Set(["openDot", "openLibrary", "webScheduled", "webPlugins", "oauthBridge"]);
  let libraryQueryDraft = "";
  let pluginQueryDraft = "";
  let scheduledDraft = { title: "", prompt: "", schedule: "" };
  let oauthBridgeLastRefresh = 0;
  let oauthBridgeEditor = null;
  let oauthBridgeMappingEditor = null;
  let oauthBridgeSelectedAppType = "";
  let oauthBridgeLogTarget = null;
  let oauthBridgeDeleteId = "";
  const nativeRouteData = {
    openLibrary: { loading: false, loaded: false, error: "", items: [], query: "" },
    webScheduled: { loading: false, loaded: false, error: "", items: [], creating: false },
    webPlugins: { loading: false, loaded: false, error: "", home: {}, installed: [], query: "" },
  };
  const turnChangeRegistry = new Map();
  try {
    sidebarCollapsed = localStorage.getItem("local.chatgpt.plus.sidebar-collapsed") === "1";
    const storedSidebarWidth = Number(localStorage.getItem("local.chatgpt.plus.sidebar-width-v1"));
    if (Number.isFinite(storedSidebarWidth) && storedSidebarWidth > 0) sidebarWidth = storedSidebarWidth;
    sidebarProjectCollapsed = localStorage.getItem("local.chatgpt.plus.sidebar-projects-collapsed") === "1";
    sidebarRecentCollapsed = localStorage.getItem("local.chatgpt.plus.sidebar-recent-collapsed") === "1";
  } catch (_) {}
  applySidebarWidth(sidebarWidth, false, false);
  let lastInfoMessage = "";
  let voiceCapture = null;
  let voicePlayback = null;
  let voiceMuted = false;
  let voiceAudioReady = false;
  let composerAttachments = [];
  let dictationActive = false;
  let dictationBase = "";
  let configDraftInstructions = null;
  let threadSearchTimer = null;
  let threadSearchQuery = "";
  let settingsPage = "general";
  let settingsSearch = "";
  let dotDraft = "";
  let externalAgentSelections = new Set();
  let copyRegistry = new Map();
  let copyCounter = 0;
  let visualizationRegistry = new Map();
  let visualizationCounter = 0;
  const markdownRenderCache = new Map();
  let visualizationModal = null;
  let previewPanel = null;
  let conversationRenderMode = "artifact";
  let summaryPanelOpen = true;
  let summaryPanelWidth = 384;
  let summaryShowAllSources = false;
  let rightPanelResize = null;
  let taskSectionOpen = true;
  const expandedTaskNodes = new Set();
  const activityDisclosurePrefs = new Map();
  let liveDurationTimer = null;
  let permissionConfirmOpen = false;
  let copiedCopyId = "";
  let copiedCopyTimer = null;
  let mentionContext = null;
  let mentionMenuDismissed = false;
  let mentionSelectionIndex = 0;
  let mentionSearchTimer = null;
  let mentionSearchQuery = null;
  let slashSelectionIndex = 0;
  let slashMenuDismissed = false;
  let transcriptDetailsExpanded = false;
  let forceScrollToBottom = false;
  let followBottomOnRender = true;
  let restoreScrollTop = null;
  let messageScrollThreadID = null;
  let messageScrollPinnedToBottom = true;
  let messageScrollTop = 0;
  let messageScrollRenderToken = 0;
  let messageScrollUserRevision = 0;
  let messageScrollUserRevisionOnRender = 0;
  let messageScrollUserIntentUntil = 0;
  let lastRenderedThreadID = null;
  let hasNativeState = false;
  let bootSkeletonActive = Boolean(window.webkit?.messageHandlers?.nativeBridge);
  const bootSkeletonStartedAt = Date.now();
  let settingsSkeletonPage = null;
  let settingsSkeletonUntil = 0;
  let capabilitySkeletonTab = null;
  let capabilitySkeletonUntil = 0;
  let startupApplied = false;
  let startScreen = "last";
  let appearanceTheme = "dark";
  try {
    startScreen = localStorage.getItem("local.chatgpt.plus.start-screen") || "last";
    appearanceTheme = localStorage.getItem("local.chatgpt.plus.theme") || "dark";
    conversationRenderMode = localStorage.getItem("local.chatgpt.plus.render-mode") === "terminal" ? "terminal" : "artifact";
    summaryPanelOpen = localStorage.getItem("local.chatgpt.plus.summary-panel-open") !== "0";
    summaryPanelWidth = Math.max(320, Math.min(720, Number(localStorage.getItem("local.chatgpt.plus.summary-panel-width")) || 384));
    taskSectionOpen = localStorage.getItem("local.chatgpt.plus.task-section-open") !== "0";
  } catch (_) {}

  const settingsGroups = [
    {
      title: "应用",
      items: [
        { id: "general", label: "通用", icon: "settings" },
        { id: "appearance", label: "外观", icon: "sliders" },
        { id: "notifications", label: "通知", icon: "alert" },
        { id: "voice", label: "语音", icon: "mic" },
        { id: "configuration", label: "配置", icon: "sliders" },
        { id: "personalization", label: "个性化", icon: "compose" },
        { id: "keyboard", label: "键盘快捷键", icon: "chat" },
      ],
    },
    {
      title: "数据与隐私",
      items: [
        { id: "import", label: "导入", icon: "folderPlus" },
        { id: "archived", label: "已归档聊天", icon: "folder" },
        { id: "storage", label: "设备存储", icon: "library" },
      ],
    },
    {
      title: "集成",
      items: [
        { id: "plugins", label: "插件", icon: "plugin" },
      ],
    },
    {
      title: "编程",
      items: [
        { id: "hooks", label: "Hooks", icon: "sliders" },
        { id: "modelProviders", label: "模型提供商", icon: "cloud" },
        { id: "connections", label: "连接", icon: "plugin" },
        { id: "codeReview", label: "代码审查", icon: "check" },
        { id: "git", label: "Git", icon: "folder" },
      ],
    },
  ];

  const settingsTitles = {
    general: ["通用", "设置应用语言、权限和工作方式"],
    appearance: ["外观", "设置界面主题与显示效果"],
    notifications: ["通知", "设置任务完成时的系统提示"],
    voice: ["语音", "选择 ChatGPT 语音并检查语音模式"],
    configuration: ["配置", "查看当前客户端专属 Codex 配置"],
    personalization: ["个性化", "写入此客户端的全局开发者指令"],
    keyboard: ["键盘快捷键", "查看当前已接入的快捷键"],
    import: ["导入", "导入其他本机智能体的配置"],
    archived: ["已归档聊天", "查看并恢复已归档的会话"],
    storage: ["设备存储", "查看专属 CODEX_HOME 与 SQLite 路径"],
    plugins: ["插件", "管理与安装当前客户端插件"],
    hooks: ["Hooks", "查看当前客户端可用的 Hooks"],
    modelProviders: ["模型提供商", "查看当前模型提供商配置"],
    connections: ["连接", "查看可用 Apps 与连接器"],
    codeReview: ["代码审查", "查看代码审查相关设置"],
    git: ["Git", "查看当前会话的仓库信息"],
  };
  const capDraft = {
    pluginName: "",
    pluginMarketplace: "",
    pluginRemote: "",
    marketplaceSource: "",
    mcpName: "",
    mcpUrl: "",
    mcpCommand: "",
    mcpArgs: "",
    mcpEnv: "",
  };

  const SLASH_COMMANDS = [
    { name: "new", aliases: ["clear"], label: "新聊天", description: "开始一个新会话", usage: "/new" },
    { name: "model", label: "模型", description: "选择模型和推理等级", usage: "/model" },
    { name: "permissions", aliases: ["approvals"], label: "权限", description: "切换只读、请求批准或完全访问", usage: "/permissions" },
    { name: "compact", label: "压缩上下文", description: "压缩当前会话上下文", usage: "/compact" },
    { name: "review", label: "代码审查", description: "审查当前未提交更改", usage: "/review" },
    { name: "rename", label: "重命名会话", description: "重命名当前会话", usage: "/rename <名称>", requiresArgs: true },
    { name: "fork", label: "创建副本", description: "Fork 当前会话", usage: "/fork" },
    { name: "archive", label: "归档会话", description: "归档当前会话", usage: "/archive" },
    { name: "delete", label: "删除会话", description: "删除当前会话", usage: "/delete" },
    { name: "copy", label: "复制回复", description: "复制最后一条助手回复", usage: "/copy" },
    { name: "status", label: "会话状态", description: "显示模型、权限、上下文和额度摘要", usage: "/status" },
    { name: "skills", label: "Skills", description: "打开 Skills 管理", usage: "/skills" },
    { name: "plugins", label: "插件", description: "打开插件管理", usage: "/plugins" },
    { name: "mcp", label: "MCP", description: "打开 MCP 管理", usage: "/mcp" },
    { name: "import", label: "导入配置", description: "打开官方配置导入页", usage: "/import" },
    { name: "hooks", label: "Hooks", description: "打开 Hooks 设置", usage: "/hooks" },
    { name: "pwd", label: "当前目录", description: "显示当前会话工作目录", usage: "/pwd" },
    { name: "usage", label: "套餐额度", description: "刷新并显示 ChatGPT 套餐周额度", usage: "/usage" },
  ];

  const $ = (selector) => document.querySelector(selector);
  const esc = (value) =>
    String(value ?? "")
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;")
      .replaceAll("'", "&#39;");
  const escAttr = esc;

  function send(action, payload = {}) {
    const handler = window.webkit?.messageHandlers?.nativeBridge;
    if (!handler) {
      console.log("[bridge]", action, payload);
      return;
    }
    handler.postMessage({ action, payload });
  }

  function formatTime(seconds) {
    if (!seconds) return "";
    const date = new Date(Number(seconds) * 1000);
    if (Number.isNaN(date.getTime())) return "";
    const pad = (n) => String(n).padStart(2, "0");
    return `${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
  }

  function sessionTitle(thread) {
    const raw = String(thread?.title || "未命名会话").trim() || "未命名会话";
    if (/^\d{8}-/.test(raw)) return raw;
    let timestamp = Number(thread?.createdAt || thread?.updatedAt || 0);
    if (!Number.isFinite(timestamp) || timestamp <= 0) timestamp = Date.now() / 1000;
    if (timestamp > 10000000000) timestamp /= 1000;
    const date = new Date(timestamp * 1000);
    const pad = (value) => String(value).padStart(2, "0");
    const dateKey = `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}`;
    let cleaned = raw
      .replace(/^(?:#{1,6}\s+|>\s+|[-*+]\s+|\d+[.)]\s+)/, "")
      .replaceAll("`", "")
      .replace(/[\\/:*?"<>|]+/g, "-")
      .replace(/\s+/g, " ")
      .replace(/\s*-\s*/g, "-")
      .trim()
      .replace(/[.。,，;；-]+$/g, "");
    cleaned = Array.from(cleaned || "未命名会话").slice(0, 24).join("").trim();
    return `${dateKey}-${cleaned || "未命名会话"}`;
  }

  function formatResetTime(timestamp) {
    if (!timestamp) return "重置时间未知";
    let number = Number(timestamp);
    if (!Number.isFinite(number)) return "重置时间未知";
    if (number < 100000000000) number *= 1000;
    const date = new Date(number);
    if (Number.isNaN(date.getTime())) return "重置时间未知";
    const pad = (n) => String(n).padStart(2, "0");
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
  }

  function formatResetCountdown(timestamp) {
    if (!timestamp) return "重置时间未知";
    let number = Number(timestamp);
    if (!Number.isFinite(number)) return "重置时间未知";
    if (number < 100000000000) number *= 1000;
    const seconds = Math.max(0, Math.floor((number - Date.now()) / 1000));
    if (seconds >= 86400) {
      const days = Math.floor(seconds / 86400);
      const hours = Math.floor((seconds % 86400) / 3600);
      return hours > 0 ? `${days} 天 ${hours} 小时后重置` : `${days} 天后重置`;
    }
    if (seconds >= 3600) {
      const hours = Math.floor(seconds / 3600);
      const minutes = Math.floor((seconds % 3600) / 60);
      return minutes > 0 ? `${hours} 小时 ${minutes} 分钟后重置` : `${hours} 小时后重置`;
    }
    return `${Math.max(1, Math.floor(seconds / 60))} 分钟后重置`;
  }

  function quotaWindowRemaining(window) {
    const used = Number(window?.usedPercent ?? 0);
    return Math.max(0, Math.min(100, 100 - used));
  }

  function quotaWindowLabel(window, short = false) {
    const minutes = Number(window?.windowDurationMins || 0);
    if (minutes >= 10000) return short ? "每周" : "每周限额";
    if (minutes > 0 && minutes % 1440 === 0) {
      const days = Math.round(minutes / 1440);
      return short ? `${days} 天` : `${days} 天用量上限`;
    }
    if (minutes > 0 && minutes % 60 === 0) {
      const hours = Math.round(minutes / 60);
      return short ? `${hours} 小时` : `${hours} 小时用量上限`;
    }
    if (minutes > 0) return short ? `${minutes} 分钟` : `${minutes} 分钟用量上限`;
    return short ? "当前周期" : "当前周期限额";
  }

  function quotaMeterWindows(limit) {
    const candidates = [limit?.primary, limit?.secondary].filter(Boolean);
    const findWindow = (seconds) => candidates.find((window) => {
      const mins = Number(window?.windowDurationMins || 0);
      return mins > 0 && Math.abs(mins * 60 - seconds) <= 60;
    }) || null;
    const fiveHour = findWindow(18_000);
    const weekly = findWindow(604_800) || (!fiveHour ? candidates[0] || null : null);
    return {
      fiveHour,
      weekly,
      fiveHourRemaining: fiveHour ? quotaWindowRemaining(fiveHour) : null,
      weeklyRemaining: weekly ? quotaWindowRemaining(weekly) : null,
    };
  }

  function quotaGaugeMarkup(limit) {
    const available = Boolean(limit?.available);
    const meter = quotaMeterWindows(limit);
    const symbol = `<svg class="quota-meter-symbol" width="14" height="14" viewBox="0 0 12 12" aria-hidden="true"><path d="M5.00625 1.809375c0.553125-0.54375 1.434375-0.54375 1.9875 0l3.196875 3.196875c0.54375 0.553125 0.54375 1.434375 0 1.9875l-3.196875 3.196875c-0.553125 0.54375-1.434375 0.54375-1.9875 0l-3.196875-3.196875c-0.54375-0.553125-0.54375-1.434375 0-1.9875l3.196875-3.196875z" fill="currentColor"/></svg>`;
    if (!available || (!meter.fiveHour && !meter.weekly)) {
      return `<span class="quota-meter-fallback">${symbol}</span>`;
    }
    let segments = "";
    if (meter.fiveHour && meter.weekly) {
      segments += `
        <g class="quota-meter-segment" data-window="five-hour">
          <path d="M6.4244 7.9652 A12.5 12.5 0 0 1 25.5756 7.9652" stroke="var(--quota-meter-track)" stroke-linecap="round"/>
          <path class="quota-meter-fill ${meter.fiveHourRemaining < 15 ? "low" : ""}" d="M6.4244 7.9652 A12.5 12.5 0 0 1 25.5756 7.9652" pathLength="100" stroke-dasharray="100" stroke-dashoffset="${100 - meter.fiveHourRemaining}" stroke-linecap="round"/>
        </g>
        <g class="quota-meter-segment" data-window="weekly">
          <path d="M3.6899 13.8294 A12.5 12.5 0 1 0 28.3101 13.8294" stroke="var(--quota-meter-track)" stroke-linecap="round"/>
          <path class="quota-meter-fill ${meter.weeklyRemaining < 15 ? "low" : ""}" d="M3.6899 13.8294 A12.5 12.5 0 1 0 28.3101 13.8294" pathLength="100" stroke-dasharray="100" stroke-dashoffset="${100 - meter.weeklyRemaining}" stroke-linecap="round"/>
        </g>
      `;
    } else {
      const remainingValue = meter.fiveHour ? meter.fiveHourRemaining : meter.weeklyRemaining;
      segments = `
        <g class="quota-meter-segment" data-window="${meter.fiveHour ? "five-hour" : "weekly"}">
          <path d="M16 3.5 A12.5 12.5 0 1 1 16 28.5 A12.5 12.5 0 1 1 16 3.5" stroke="var(--quota-meter-track)" stroke-linecap="round"/>
          <path class="quota-meter-fill ${remainingValue < 15 ? "low" : ""}" d="M16 3.5 A12.5 12.5 0 1 1 16 28.5 A12.5 12.5 0 1 0 16 3.5" pathLength="100" stroke-dasharray="100" stroke-dashoffset="${100 - remainingValue}" stroke-linecap="round"/>
        </g>
      `;
    }
    return `<svg class="quota-meter-svg" viewBox="2.5 2.5 27 27" fill="none" stroke-width="2" aria-hidden="true">${segments}</svg>${symbol}`;
  }

  function quotaTooltipMarkup(limit) {
    if (!limit?.available) return '<span class="quota-meter-tooltip unavailable">连接 ChatGPT 网页会话</span>';
    const meter = quotaMeterWindows(limit);
    const lines = [];
    if (meter.fiveHour) lines.push(`<span>5 小时限额 · 剩余 ${meter.fiveHourRemaining}%</span>`);
    if (meter.weekly) lines.push(`<span>每周限额 · 剩余 ${meter.weeklyRemaining}%</span>`);
    if (!lines.length && limit.remainingPercent !== undefined) {
      lines.push(`<span>当前周期 · 剩余 ${Math.max(0, Math.min(100, Number(limit.remainingPercent || 0)))}%</span>`);
    }
    return `<span class="quota-meter-tooltip">${lines.join("")}</span>`;
  }

  function planLabel() {
    const raw = String(state.rateLimit.planType || state.auth.planType || "").toLowerCase();
    if (raw === "plus") return "Plus";
    if (raw === "pro") return "Pro";
    if (raw === "team" || raw.includes("business")) return "Team";
    if (raw.includes("enterprise")) return "Enterprise";
    if (raw === "go") return "Go";
    if (raw === "free") return "Free";
    return state.auth.hasChatGPTPlanUsage ? "Plus" : (state.auth.isAuthenticated ? "套餐未授权" : "未登录");
  }

  function quotaUnavailableSummary(limit) {
    const error = String(limit?.error || "");
    if (limit?.isRefreshing) return "正在读取套餐额度";
    if (/网页会话登录|webSessionRequired/i.test(error)) {
      return "需要连接本客户端自己的 ChatGPT 网页会话，才能读取实时套餐额度；现有邮箱 OAuth 登录保持不变。";
    }
    if (/401|unauthorized|no_matching_rule/i.test(error)) return "套餐授权已失效，请重新授权";
    if (/usageUnavailable/i.test(error)) return "当前套餐未提供用量数据";
    if (/超时|timeout|network|offline|无法连接/i.test(error)) return "网络暂时不可用，请稍后重试";
    if (error) return error;
    return "正在读取套餐额度";
  }

  function runtimeFor(threadId) {
    return state.runtimes.find((runtime) => runtime.threadId === threadId) || null;
  }

  function formatTokenCount(value) {
    const number = Number(value || 0);
    if (number >= 1000000) return `${(number / 1000000).toFixed(number >= 10000000 ? 0 : 1)}M`;
    if (number >= 1000) return `${(number / 1000).toFixed(number >= 100000 ? 0 : 1)}k`;
    return String(number);
  }

  function taskStatusLabel(status) {
    switch (status) {
      case "completed": return "已完成";
      case "inProgress":
      case "in_progress":
      case "running": return "执行中";
      case "failed": return "失败";
      case "declined": return "已拒绝";
      case "pending": return "等待";
      default: return status || "等待";
    }
  }

  function taskKindLabel(kind) {
    switch (String(kind || "task").toLowerCase()) {
      case "command": return "命令";
      case "file": return "文件";
      case "mcp": return "MCP";
      case "search":
      case "websearch": return "搜索";
      case "agent":
      case "subagent": return "子智能体";
      case "compact": return "上下文压缩";
      case "review": return "代码审查";
      case "sleep": return "等待";
      case "delegation": return "委派";
      default: return "任务";
    }
  }

  function reasoningLabel(value) {
    switch (String(value || "").toLowerCase()) {
      case "minimal": return "轻度";
      case "low": return "轻度";
      case "medium": return "中等";
      case "high": return "高";
      case "xhigh": return "超高";
      case "max": return "极高";
      case "ultra": return "极致";
      case "persistent": return "持续";
      default: return value || "";
    }
  }

  function currentModel() {
    return (state.models || []).find((item) => item.slug === state.selectedModelSlug) || null;
  }

  function shortModelName(model) {
    return String(model?.displayName || model?.slug || "").trim();
  }

  function serviceTierLabel(tierId) {
    const model = currentModel();
    const tier = (model?.serviceTiers || []).find((item) => item.id === tierId);
    const raw = String(tier?.name || tierId || "").toLowerCase();
    if (raw === "fast" || raw === "priority") return "即时";
    if (raw === "standard") return "标准";
    if (raw === "flex") return "弹性";
    return tier?.name || "";
  }

  function activeModelSpeedLabel() {
    const model = currentModel();
    if (!model) return "选择模型";
    const modelName = shortModelName(model);
    if (state.connection.selectedReasoningEffort) {
      return `${modelName} ${reasoningLabel(state.connection.selectedReasoningEffort)}`.trim();
    }
    if (state.connection.selectedServiceTier) {
      return `${modelName} ${serviceTierLabel(state.connection.selectedServiceTier)}`.trim();
    }
    return modelName || "选择模型";
  }

  function dialGeometry(efforts, selectedIndex) {
    const last = Math.max(1, efforts.length - 1);
    const ratioAt = (index) => efforts.length > 1 ? Math.max(0, Math.min(1, index / last)) : 0.5;
    const positions = efforts.map((_, index) => {
      const ratio = ratioAt(index);
      const percent = (ratio * 100).toFixed(3);
      const px = 14 * (1 - ratio);
      return `calc(${percent}% + ${px.toFixed(2)}px)`;
    });
    const ratio = ratioAt(selectedIndex);
    let fill = "0px";
    if (ratio > 0) {
      const percent = (ratio * 100).toFixed(3);
      const px = 14 * (1 - 2 * ratio);
      fill = px >= 0
        ? `calc(${percent}% + ${px.toFixed(2)}px)`
        : `calc(${percent}% - ${Math.abs(px).toFixed(2)}px)`;
    }
    return { positions, fill };
  }

  function formatRetirement(timestamp, fallback = "") {
    const number = Number(timestamp || 0);
    if (number > 100000000000) {
      const date = new Date(number);
      if (!Number.isNaN(date.getTime())) return `将于 ${date.getMonth() + 1}月${date.getDate()}日下线`;
    } else if (number > 1000000000) {
      const date = new Date(number * 1000);
      if (!Number.isNaN(date.getTime())) return `将于 ${date.getMonth() + 1}月${date.getDate()}日下线`;
    }
    return fallback || "";
  }

  function setSidebarCollapsed(next) {
    sidebarCollapsed = Boolean(next);
    try {
      localStorage.setItem("local.chatgpt.plus.sidebar-collapsed", sidebarCollapsed ? "1" : "0");
    } catch (_) {}
    render();
  }

  function sidebarMaxWidth() {
    return Math.max(SIDEBAR_MIN_WIDTH, Math.min(SIDEBAR_MAX_WIDTH, Math.floor(window.innerWidth - 520)));
  }

  function applySidebarWidth(rawWidth, persist = false, syncInset = true) {
    const numeric = Number(rawWidth);
    sidebarWidth = Math.round(Math.max(SIDEBAR_MIN_WIDTH, Math.min(sidebarMaxWidth(), Number.isFinite(numeric) ? numeric : SIDEBAR_DEFAULT_WIDTH)));
    document.documentElement.style.setProperty("--sidebar-width", `${sidebarWidth}px`);
    const resizer = document.querySelector("#sidebar-resizer");
    if (resizer) {
      resizer.setAttribute("aria-valuemin", String(SIDEBAR_MIN_WIDTH));
      resizer.setAttribute("aria-valuemax", String(sidebarMaxWidth()));
      resizer.setAttribute("aria-valuenow", String(sidebarWidth));
    }
    if (persist) {
      try { localStorage.setItem("local.chatgpt.plus.sidebar-width-v1", String(sidebarWidth)); } catch (_) {}
    }
    if (syncInset) syncNativeRouteInset();
  }

  function sidebarInsetWidth() {
    if (sidebarCollapsed) return 0;
    const sidebar = $("#sidebar");
    return Math.max(0, Math.round(sidebar?.getBoundingClientRect?.().width || 260));
  }

  function syncNativeRouteInset() {
    const width = sidebarInsetWidth();
    const key = String(width);
    if (key === lastNativeRouteInset) return;
    lastNativeRouteInset = key;
    send("syncNativeRouteInset", { width });
  }

  function openNativeRoute(route) {
    if (localNativeRoutes.has(route)) {
      if (nativeRoute && !localNativeRoutes.has(nativeRoute)) send("hideNativeRoute");
      nativeRoute = route;
      renderSidebar();
      renderMain();
      if (route === "oauthBridge") {
        requestAnimationFrame(() => {
          const scroller = document.querySelector(".oauth-bridge-content");
          if (scroller) scroller.scrollTop = 0;
        });
      }
      loadLocalNativeRoute(route);
      return;
    }
    nativeRoute = route;
    send("openNativeRoute", { page: route });
    renderSidebar();
    syncNativeRouteInset();
  }

  function closeNativeRoute() {
    if (!nativeRoute) return;
    const previousRoute = nativeRoute;
    nativeRoute = null;
    if (previousRoute === "oauthBridge") {
      const hadLog = Boolean(oauthBridgeLogTarget);
      oauthBridgeEditor = null;
      oauthBridgeMappingEditor = null;
      oauthBridgeLogTarget = null;
      oauthBridgeDeleteId = "";
      if (hadLog) send("oauthBridgeClearLogs");
    }
    if (!localNativeRoutes.has(previousRoute)) send("hideNativeRoute");
    renderSidebar();
    renderMain();
  }

  window.__nativeWebAuthenticated = () => {
    nativeWebAuthSucceeded = true;
    const library = nativeRouteData.openLibrary;
    library.loaded = false;
    library.loading = false;
    library.error = "";
  };

  window.__nativeRouteClosed = () => {
    const previousRoute = nativeRoute;
    // A close notification can arrive after the user already switched from a
    // remote overlay route to a local native route. Do not clear that new route.
    if (!previousRoute || localNativeRoutes.has(previousRoute)) return;
    const shouldResumeLocalRoute = nativeWebAuthSucceeded && previousRoute === "webLogin";
    const resumeRoute = shouldResumeLocalRoute ? pendingLocalRouteAfterWebLogin : null;
    nativeRoute = null;
    nativeWebAuthSucceeded = false;
    pendingLocalRouteAfterWebLogin = null;
    renderSidebar();
    if (resumeRoute) {
      openNativeRoute(resumeRoute);
    } else if (previousRoute) {
      renderMain();
    }
  };

  function nativeWebFetch(path, method = "GET", body = null) {
    return new Promise((resolve, reject) => {
      if (!window.webkit?.messageHandlers?.nativeBridge) {
        reject(new Error("当前界面未连接本机 ChatGPT 服务"));
        return;
      }
      const requestId = `route-${Date.now()}-${++nativeRouteFetchSequence}`;
      const timer = setTimeout(() => {
        nativeRouteFetchWaiters.delete(requestId);
        reject(new Error("ChatGPT 接口请求超时"));
      }, 22000);
      nativeRouteFetchWaiters.set(requestId, { resolve, reject, timer });
      send("nativeWebFetch", { requestId, path, method, body });
    });
  }

  window.__nativeWebFetchResult = (payload) => {
    if (!payload?.requestId) return;
    const waiter = nativeRouteFetchWaiters.get(payload.requestId);
    if (!waiter) return;
    nativeRouteFetchWaiters.delete(payload.requestId);
    clearTimeout(waiter.timer);
    if (payload.ok) waiter.resolve(payload.body);
    else waiter.reject(new Error(payload.error || "ChatGPT 接口请求失败"));
  };

  function nativeRouteBodyItems(body) {
    if (Array.isArray(body)) return body;
    for (const key of ["items", "data", "results", "plugins", "files", "nodes"]) {
      if (Array.isArray(body?.[key])) return body[key];
    }
    if (Array.isArray(body?.automations)) return body.automations;
    return [];
  }

  function localRouteErrorMessage(error) {
    return String(error?.message || error || "加载失败");
  }

  async function loadLocalNativeRoute(route, options = {}) {
    if (route === "openDot") {
      if (!state.dot?.isLoaded && !state.dot?.isLoading) send("openDot");
      return;
    }
    if (route === "oauthBridge") {
      const now = Date.now();
      if (!options.force && now - oauthBridgeLastRefresh < 2500) return;
      oauthBridgeLastRefresh = now;
      send("oauthBridgeRefresh");
      return;
    }
    if (route === "openLibrary") {
      const data = nativeRouteData.openLibrary;
      if (data.loading || (data.loaded && !options.force)) return;
      data.loading = true;
      data.error = "";
      renderMain();
      try {
        const query = encodeURIComponent(data.query || "");
        const path = data.query
          ? `/backend-api/files/library/search?q=${query}&limit=40`
          : "/backend-api/files/library/recents?limit=40&exclude_saved_responses=true&providers%5B%5D=native";
        const body = await nativeWebFetch(path);
        data.items = nativeRouteBodyItems(body);
        data.loaded = true;
      } catch (error) {
        data.error = localRouteErrorMessage(error);
      } finally {
        data.loading = false;
        if (nativeRoute === route) renderMain();
      }
      return;
    }
    if (route === "webScheduled") {
      const data = nativeRouteData.webScheduled;
      if (data.loading || (data.loaded && !options.force)) return;
      data.loading = true;
      data.error = "";
      renderMain();
      try {
        const body = await nativeWebFetch("/backend-api/automations?limit=100", "GET");
        data.items = nativeRouteBodyItems(body).map((entry) => entry?.automation ? entry.automation : entry);
        data.loaded = true;
      } catch (error) {
        data.error = localRouteErrorMessage(error);
      } finally {
        data.loading = false;
        if (nativeRoute === route) renderMain();
      }
      return;
    }
    if (route === "webPlugins") {
      const data = nativeRouteData.webPlugins;
      if (data.loading || (data.loaded && !options.force)) return;
      data.loading = true;
      data.error = "";
      renderMain();
      try {
        const query = String(data.query || "").trim();
        const [home, installed] = await Promise.all([
          nativeWebFetch(query ? `/backend-api/ps/plugins/search?q=${encodeURIComponent(query)}` : "/backend-api/ps/plugins/home", "GET"),
          nativeWebFetch("/backend-api/ps/plugins/installed", "GET").catch(() => ({ items: [] })),
        ]);
        data.home = home || {};
        data.installed = nativeRouteBodyItems(installed);
        data.loaded = true;
      } catch (error) {
        data.error = localRouteErrorMessage(error);
      } finally {
        data.loading = false;
        if (nativeRoute === route) renderMain();
      }
    }
  }

  const avatarColorNames = ["blue", "purple", "green", "yellow", "red"];

  function avatarColorName(value) {
    const source = String(value || "").split("__")[0];
    if (!source) return "gray";
    let hash = 0;
    for (const character of source) {
      hash = (31 * hash + (character.codePointAt(0) || 0)) % avatarColorNames.length;
    }
    return avatarColorNames[hash];
  }

  function normalizedAvatarUrl(value) {
    const raw = String(value || "").trim();
    if (!raw) return "";
    if (/^https?:\/\//i.test(raw) || /^data:image\//i.test(raw)) return raw.slice(0, 2048);
    if (raw.startsWith("/")) return `https://chatgpt.com${raw}`.slice(0, 2048);
    return "";
  }

  function initialsForSource(value) {
    const trimmed = String(value ?? "").trim();
    if (!trimmed) return "?";
    const words = trimmed.split(/\s+/);
    const first = words[0]?.charAt(0) || "";
    const last = words.length > 1 ? (words[words.length - 1]?.charAt(0) || "") : "";
    return `${first}${last}`.toUpperCase() || "?";
  }

  function currentAccountAvatarInfo() {
    const accounts = Array.isArray(state.auth.accounts) ? state.auth.accounts : [];
    const active = accounts.find((account) => account.isActive) || {};
    return {
      name: state.auth.name || state.auth.email || "",
      colorKey: state.auth.avatarColorKey || active.avatarColorKey || active.id || "",
      url: state.auth.avatarUrl || active.avatarUrl || "",
    };
  }

  function accountAvatarInfo(account) {
    return {
      name: account?.name || account?.email || "",
      colorKey: account?.avatarColorKey || account?.id || "",
      url: account?.avatarUrl || "",
    };
  }

  function avatarMarkup({ name, colorKey, url, className = "" }) {
    const color = colorKey ? avatarColorName(colorKey) : "gray";
    const imageUrl = normalizedAvatarUrl(url);
    const classes = ["avatar", `avatar-${color}`, className].filter(Boolean).join(" ");
    return `<span class="${escAttr(classes)}" aria-hidden="true"><span class="avatar-initials">${esc(initialsForSource(name))}</span>${imageUrl ? `<img class="avatar-image" src="${escAttr(imageUrl)}" alt="" draggable="false" referrerpolicy="no-referrer" />` : ""}</span>`;
  }

  function currentAvatarMarkup(className = "") {
    return avatarMarkup({ ...currentAccountAvatarInfo(), className });
  }

  function orderedProjects(projects = state.projects) {
    const source = Array.isArray(projects) ? projects : [];
    const pinned = Array.isArray(state.pinnedProjectIDs) ? state.pinnedProjectIDs : [];
    const pinnedOrder = new Map();
    pinned.forEach((projectID, index) => {
      if (projectID && !pinnedOrder.has(projectID)) pinnedOrder.set(projectID, index);
    });
    return [...source].sort((left, right) => {
      const leftPinned = pinnedOrder.has(left.id);
      const rightPinned = pinnedOrder.has(right.id);
      if (leftPinned || rightPinned) {
        if (leftPinned && rightPinned) return pinnedOrder.get(left.id) - pinnedOrder.get(right.id);
        return leftPinned ? -1 : 1;
      }
      return (left.position ?? 0) - (right.position ?? 0);
    });
  }

  function isProjectPinned(projectID) {
    return Array.isArray(state.pinnedProjectIDs) && state.pinnedProjectIDs.includes(projectID);
  }

  document.addEventListener("error", (event) => {
    const image = event.target;
    if (image instanceof HTMLImageElement && image.classList.contains("avatar-image")) {
      image.remove();
    }
  }, true);

  function accountPlanLabel(planType) {
    const raw = String(planType || "").toLowerCase();
    if (raw === "plus") return "Plus";
    if (raw === "pro") return "Pro";
    if (raw === "team" || raw.includes("business")) return "Team";
    if (raw.includes("enterprise")) return "Enterprise";
    if (raw === "go") return "Go";
    if (raw === "free") return "Free";
    return raw ? planType : "个人账户";
  }

  function registerCopyText(value) {
    const text = String(value ?? "");
    const id = `copy-${stableHashString(text)}`;
    copyRegistry.set(id, text);
    if (copyRegistry.size > 2000) {
      const oldest = copyRegistry.keys().next().value;
      if (oldest !== undefined) copyRegistry.delete(oldest);
    }
    return id;
  }

  function registerVisualization(file) {
    const normalizedFile = String(file || "").trim();
    const threadId = state.selectedThreadID || state.selectedThread?.id || "";
    const id = `viz-${stableHashString(`${threadId}\u0000${normalizedFile}`)}`;
    visualizationRegistry.set(id, { file: normalizedFile, threadId });
    if (visualizationRegistry.size > 500) {
      const oldest = visualizationRegistry.keys().next().value;
      if (oldest !== undefined) visualizationRegistry.delete(oldest);
    }
    return id;
  }

  function stableHashString(value) {
    const text = String(value ?? "");
    let first = 0x811c9dc5;
    let second = 0x9e3779b9;
    for (let index = 0; index < text.length; index += 1) {
      const code = text.charCodeAt(index);
      first ^= code;
      first = Math.imul(first, 0x01000193);
      second ^= code + index;
      second = Math.imul(second, 0x85ebca6b);
    }
    return `${(first >>> 0).toString(36)}${(second >>> 0).toString(36)}`;
  }

  function safeMarkdownURL(rawURL) {
    const value = String(rawURL || "").trim();
    if (!value) return "";
    if (!/^(?:https?:\/\/|mailto:)/i.test(value)) return "";
    try {
      const parsed = new URL(value, "https://codex.invalid/");
      if (parsed.protocol === "http:" || parsed.protocol === "https:" || parsed.protocol === "mailto:") {
        return parsed.href;
      }
    } catch (_) {}
    return "";
  }

  function normalizeLocalPreviewPath(value) {
    let raw = String(value || "").trim();
    if (!raw) return "";
    if (/^file:\/\//i.test(raw)) {
      try { raw = decodeURIComponent(new URL(raw).pathname); } catch (_) { return ""; }
    }
    if (/^(?:https?:|mailto:|data:|javascript:|vbscript:)/i.test(raw)) return "";
    raw = raw.replaceAll("\\", "/");
    const absolute = raw.startsWith("/");
    const parts = [];
    for (const segment of raw.split("/")) {
      if (!segment || segment === ".") continue;
      if (segment === "..") {
        if (parts.length) parts.pop();
        continue;
      }
      parts.push(segment);
    }
    return `${absolute ? "/" : ""}${parts.join("/")}`;
  }

  function resolveLocalPreviewPath(path, root = "") {
    const normalizedPath = normalizeLocalPreviewPath(path);
    if (!normalizedPath) return "";
    const normalizedRoot = normalizeLocalPreviewPath(root || state.selectedThread?.cwd || "");
    if (normalizedPath.startsWith("/")) {
      if (normalizedRoot && normalizedPath.startsWith(`${normalizedRoot.replace(/\/+$/, "")}/`)) return normalizedPath;
      if (/^\/(?:Users|private|tmp|var|Volumes|Applications|Library)(?:\/|$)/.test(normalizedPath)) return normalizedPath;
      if (normalizedRoot) {
        return normalizeLocalPreviewPath(`${normalizedRoot.replace(/\/+$/, "")}/${normalizedPath.replace(/^\/+/, "")}`);
      }
      return normalizedPath;
    }
    if (!normalizedRoot) return normalizedPath;
    return normalizeLocalPreviewPath(`${normalizedRoot.replace(/\/+$/, "")}/${normalizedPath}`);
  }

  function localPreviewSchemeURL(path, root = "") {
    const absolute = resolveLocalPreviewPath(path, root);
    if (!absolute) return "";
    return `chatgptplus-file://local${absolute.split("/").map((segment) => encodeURIComponent(segment)).join("/")}`;
  }

  function localPreviewTarget(rawURL, baseDir) {
    const raw = String(rawURL || "").trim();
    if (!raw) return null;
    if (/^(?:https?:)/i.test(raw)) {
      const safe = safeMarkdownURL(raw);
      return safe ? { kind: "remote", url: safe } : null;
    }
    if (/^mailto:/i.test(raw)) return { kind: "external", url: safeMarkdownURL(raw) };
    if (raw.startsWith("#") || /^(?:javascript:|vbscript:|data:)/i.test(raw)) return null;
    let path = raw;
    try { path = decodeURIComponent(raw); } catch (_) {}
    const normalized = normalizeLocalPreviewPath(path);
    return normalized ? { kind: "local", path: normalized, root: baseDir || state.selectedThread?.cwd || "" } : null;
  }

  function renderInlineMarkdown(rawText, baseDir = "") {
    const tokens = [];
    const stash = (html) => {
      const index = tokens.length;
      tokens.push(html);
      return `\uE100t${index}\uE101`;
    };
    let value = String(rawText ?? "");
    value = value.replace(/`([^`\n]+)`/g, (_, code) => stash(`<code>${esc(code)}</code>`));
    value = value.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, (match, label, url) => {
      const target = localPreviewTarget(url, baseDir);
      if (!target) return match;
      if (target.kind === "remote") {
        return stash(`<img class="md-inline-image" src="${escAttr(target.url)}" alt="${escAttr(label || "image")}" loading="lazy" />`);
      }
      if (target.kind === "local") {
        const absolutePath = resolveLocalPreviewPath(target.path, target.root);
        const previewURL = localPreviewSchemeURL(absolutePath);
        const imageHTML = previewURL
          ? `<img src="${escAttr(previewURL)}" alt="${escAttr(label || "image")}" loading="lazy" />`
          : `<span class="md-local-file-icon">${icons.image}</span>`;
        return stash(`<button class="md-local-image" data-action="openPreview" data-path="${escAttr(absolutePath)}" data-root="${escAttr(target.root)}" title="在右侧预览 ${escAttr(label || target.path)}">${imageHTML}<span class="md-local-image-label">${esc(label || target.path)} · 点击预览</span></button>`);
      }
      return match;
    });
    value = value.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (match, label, url) => {
      const target = localPreviewTarget(url, baseDir);
      if (!target) return match;
      if (target.kind === "external" || target.kind === "remote") {
        return stash(`<a class="md-link" role="link" tabindex="0" data-action="openExternalURL" data-url="${escAttr(target.url)}">${renderInlineMarkdown(label, baseDir)}</a>`);
      }
      if (target.kind === "local") {
        const absolutePath = resolveLocalPreviewPath(target.path, target.root);
        return stash(`<button class="md-local-link" data-action="openPreview" data-path="${escAttr(absolutePath)}" data-root="${escAttr(target.root)}">${icons.file}<span>${renderInlineMarkdown(label, baseDir)}</span></button>`);
      }
      return match;
    });
    value = value.replace(/https?:\/\/[^\s<>"')]+/g, (match) => {
      let url = match;
      let suffix = "";
      while (/[.,;:!?]$/.test(url)) {
        suffix = url.slice(-1) + suffix;
        url = url.slice(0, -1);
      }
      const safe = safeMarkdownURL(url);
      if (!safe) return match;
      return stash(`<a class="md-link" role="link" tabindex="0" data-action="openExternalURL" data-url="${escAttr(safe)}">${esc(url)}</a>`) + suffix;
    });
    value = esc(value)
      .replace(/\*\*([^*\n]+)\*\*/g, "<strong>$1</strong>")
      .replace(/__([^_\n]+)__/g, "<strong>$1</strong>")
      .replace(/~~([^~\n]+)~~/g, "<del>$1</del>")
      .replace(/(^|[\s(])\*([^*\n]+)\*(?=$|[\s).,!?:;])/g, "$1<em>$2</em>")
      .replace(/\n/g, "<br>");
    tokens.forEach((html, index) => {
      value = value.split(`\uE100t${index}\uE101`).join(html);
    });
    return value;
  }

  function renderCodeBlock(language, code) {
    const rawLanguage = String(language || "text").trim().split(/\s+/)[0] || "text";
    const safeLanguage = rawLanguage.toLowerCase().replace(/[^a-z0-9_+#.-]/g, "") || "text";
    const copyId = registerCopyText(code);
    return `
      <div class="md-code-block">
        <div class="md-code-head">
          <span class="md-code-lang">${esc(rawLanguage)}</span>
          <button class="md-copy-btn" data-action="copyText" data-copy-id="${escAttr(copyId)}">${icons.copy}<span>复制</span></button>
        </div>
        <pre class="md-code-body"><code class="language-${escAttr(safeLanguage)}">${esc(code)}</code></pre>
      </div>
    `;
  }

  function renderDiffText(diff) {
    return String(diff || "").split("\n").map((line) => {
      let cls = "diff-line";
      if (line.startsWith("+++") || line.startsWith("---") || line.startsWith("diff ") || line.startsWith("index ")) {
        cls += " diff-meta";
      } else if (line.startsWith("@@")) {
        cls += " diff-hunk";
      } else if (line.startsWith("+")) {
        cls += " diff-add";
      } else if (line.startsWith("-")) {
        cls += " diff-del";
      }
      return `<span class="${cls}">${esc(line || " ")}</span>`;
    }).join("\n");
  }

  function parseVisualizationDirectiveLine(line) {
    const trimmed = String(line || "").trim();
    const directive = /^::codex-inline-vis\{file="([^"]+)"\}$/.exec(trimmed);
    if (directive) return directive[1];
    const prefix = "\uE200visualize\uE202";
    const suffix = "\uE201";
    if (trimmed.startsWith(prefix) && trimmed.endsWith(suffix)) {
      const payload = trimmed.slice(prefix.length, -suffix.length);
      try {
        const parsed = JSON.parse(payload);
        if (parsed && typeof parsed.path === "string" && parsed.path.trim()) {
          return parsed.path.trim();
        }
      } catch (_) {}
    }
    return null;
  }

  function renderVisualizationDirective(file) {
    const id = registerVisualization(file);
    const filename = String(file || "").split("/").filter(Boolean).pop() || "visualization.html";
    const displayName = filename.replace(/\.html$/i, "").replace(/[-_]+/g, " ").trim() || "可视化";
    return `
      <button class="inline-visualization-card" data-action="openVisualization" data-viz-id="${escAttr(id)}">
        <span class="inline-viz-icon">${pathIcon('<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M7 15l3-3 2.5 2.5L15 12l3 3"/><circle cx="9" cy="9" r="1.2" fill="currentColor" stroke="none"/>', 18)}</span>
        <span class="inline-viz-copy"><strong>打开 ${esc(displayName)} 可视化</strong><small>${esc(filename)} · Codex 原生交互可视化</small></span>
        <span class="inline-viz-arrow">打开 ›</span>
      </button>
    `;
  }

  function renderMarkdown(text, options = {}) {
    const allowVisualizations = options.visualizations !== false;
    const baseDir = options.baseDir ?? state.selectedThread?.cwd ?? "";
    const source = String(text ?? "").replace(/\r\n?/g, "\n");
    const cacheKey = `${allowVisualizations ? "1" : "0"}\u0000${options.nested ? "1" : "0"}\u0000${baseDir}\u0000${source}`;
    const cached = markdownRenderCache.get(cacheKey);
    if (cached !== undefined) {
      markdownRenderCache.delete(cacheKey);
      markdownRenderCache.set(cacheKey, cached);
      return cached;
    }
    const lines = source.split("\n");
    const out = [];
    let index = 0;

    const splitTableRow = (line) => String(line || "")
      .trim()
      .replace(/^\|/, "")
      .replace(/\|$/, "")
      .split("|")
      .map((cell) => cell.trim());
    const isTableSeparator = (line) => {
      if (!String(line || "").includes("|")) return false;
      const cells = splitTableRow(line);
      return cells.length > 0 && cells.every((cell) => /^:?-{3,}:?$/.test(cell));
    };
    const isListLine = (line) => /^\s*(?:[-*+]|\d+[.)])\s+/.test(line);
    const isBlockStart = (line, lineIndex) => {
      const trimmed = line.trim();
      if (!trimmed) return true;
      if (/^#{1,6}\s+/.test(trimmed)) return true;
      if (/^\s*(`{3,}|~{3,})/.test(line)) return true;
      if (/^\s*>/.test(line)) return true;
      if (/^(\s*[-*_]\s*){3,}$/.test(line)) return true;
      if (isListLine(line)) return true;
      if (allowVisualizations && parseVisualizationDirectiveLine(line) !== null) return true;
      if (line.includes("|") && lineIndex + 1 < lines.length && isTableSeparator(lines[lineIndex + 1])) return true;
      return false;
    };

    while (index < lines.length) {
      const line = lines[index];
      const trimmed = line.trim();

      const fence = /^\s*(`{3,}|~{3,})(.*)$/.exec(line);
      if (fence) {
        const marker = fence[1][0];
        const minimumLength = fence[1].length;
        const language = (fence[2] || "").trim();
        const codeLines = [];
        index += 1;
        const closingPattern = new RegExp(`^\\s*${marker}{${minimumLength},}\\s*$`);
        while (index < lines.length && !closingPattern.test(lines[index])) {
          codeLines.push(lines[index]);
          index += 1;
        }
        if (index < lines.length) index += 1;
        out.push(renderCodeBlock(language, codeLines.join("\n")));
        continue;
      }

      if (allowVisualizations) {
        const visualizationFile = parseVisualizationDirectiveLine(line);
        if (visualizationFile !== null) {
          out.push(renderVisualizationDirective(visualizationFile));
          index += 1;
          continue;
        }
      }

      if (!trimmed) {
        index += 1;
        continue;
      }

      const heading = /^(#{1,6})\s+(.*)$/.exec(trimmed);
      if (heading && !/^\s{4,}/.test(line)) {
        const level = heading[1].length;
        out.push(`<h${level}>${renderInlineMarkdown(heading[2], baseDir)}</h${level}>`);
        index += 1;
        continue;
      }

      if (/^(\s*[-*_]\s*){3,}$/.test(line)) {
        out.push('<hr class="md-hr" />');
        index += 1;
        continue;
      }

      if (line.includes("|") && index + 1 < lines.length && isTableSeparator(lines[index + 1])) {
        const headers = splitTableRow(line);
        const alignments = splitTableRow(lines[index + 1]).map((cell) => {
          const left = cell.startsWith(":");
          const right = cell.endsWith(":");
          if (left && right) return "center";
          if (right) return "right";
          return "left";
        });
        index += 2;
        const rows = [];
        while (index < lines.length && lines[index].trim() && lines[index].includes("|")) {
          rows.push(splitTableRow(lines[index]));
          index += 1;
        }
        const headerHtml = headers.map((cell, cellIndex) => `<th style="text-align:${alignments[cellIndex] || "left"}">${renderInlineMarkdown(cell, baseDir)}</th>`).join("");
        const rowHtml = rows.map((row) => `<tr>${headers.map((_, cellIndex) => `<td style="text-align:${alignments[cellIndex] || "left"}">${renderInlineMarkdown(row[cellIndex] || "", baseDir)}</td>`).join("")}</tr>`).join("");
        out.push(`<div class="md-table-wrap"><table class="md-table"><thead><tr>${headerHtml}</tr></thead><tbody>${rowHtml}</tbody></table></div>`);
        continue;
      }

      if (/^\s*>/.test(line)) {
        const quoted = [];
        while (index < lines.length && (/^\s*>/.test(lines[index]) || !lines[index].trim())) {
          quoted.push(lines[index].replace(/^\s*>\s?/, ""));
          index += 1;
        }
        out.push(`<blockquote>${renderMarkdown(quoted.join("\n"), { visualizations: allowVisualizations, nested: true, baseDir })}</blockquote>`);
        continue;
      }

      if (isListLine(line)) {
        const items = [];
        let cursor = index;
        while (cursor < lines.length) {
          const match = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/.exec(lines[cursor]);
          if (match) {
            items.push({
              indent: match[1].replace(/\t/g, "  ").length,
              ordered: /\d/.test(match[2]),
              start: Number.parseInt(match[2], 10) || 1,
              text: match[3],
            });
            cursor += 1;
            continue;
          }
          if (!lines[cursor].trim()) break;
          if (/^\s{2,}/.test(lines[cursor]) && items.length) {
            items[items.length - 1].text += `\n${lines[cursor].trim()}`;
            cursor += 1;
            continue;
          }
          break;
        }
        const buildList = (start, indent) => {
          const tag = items[start].ordered ? "ol" : "ul";
          const startAttr = items[start].ordered && items[start].start !== 1 ? ` start="${items[start].start}"` : "";
          let html = `<${tag}${startAttr}>`;
          let itemIndex = start;
          while (itemIndex < items.length && items[itemIndex].indent >= indent) {
            if (items[itemIndex].indent > indent) {
              const nested = buildList(itemIndex, items[itemIndex].indent);
              html += `<li class="nested-list-wrap">${nested.html}</li>`;
              itemIndex = nested.next;
              continue;
            }
            let content = renderInlineMarkdown(items[itemIndex].text, baseDir);
            itemIndex += 1;
            if (itemIndex < items.length && items[itemIndex].indent > indent) {
              const nested = buildList(itemIndex, items[itemIndex].indent);
              content += nested.html;
              itemIndex = nested.next;
            }
            html += `<li>${content}</li>`;
          }
          html += `</${tag}>`;
          return { html, next: itemIndex };
        };
        const rendered = buildList(0, items[0].indent);
        out.push(rendered.html);
        index = cursor;
        continue;
      }

      const paragraph = [];
      while (index < lines.length && lines[index].trim() && !isBlockStart(lines[index], index)) {
        paragraph.push(lines[index].trim());
        index += 1;
      }
      if (paragraph.length) {
        out.push(`<p>${renderInlineMarkdown(paragraph.join("\n"), baseDir)}</p>`);
      } else {
        index += 1;
      }
    }

    const rendered = out.join("");
    markdownRenderCache.set(cacheKey, rendered);
    while (markdownRenderCache.size > 320) {
      const oldest = markdownRenderCache.keys().next().value;
      if (oldest === undefined) break;
      markdownRenderCache.delete(oldest);
    }
    return rendered;
  }

  function formatMessage(text) {
    return renderMarkdown(text);
  }

  function toast(message, type = "ok") {
    const root = $("#toast-root");
    if (!root || !message) return;
    const element = document.createElement("div");
    element.className = `toast ${type}`;
    element.textContent = message;
    root.appendChild(element);
    setTimeout(() => element.remove(), 4200);
  }

  window.__nativeUpdateState = (next) => {
    hasNativeState = true;
    const hasOwn = (key) => Object.prototype.hasOwnProperty.call(next || {}, key);
    const previousTranscript = state.transcript;
    const previousMessages = state.messages;
    const previousUnreadThreadIDs = state.unreadThreadIDs;
    const previousThreadID = state.selectedThreadID;
    state = Object.assign(emptyState(), next || {});
    state.auth = Object.assign(emptyState().auth, next?.auth || {});
    state.connection = Object.assign(emptyState().connection, next?.connection || {});
    state.permission = Object.assign(emptyState().permission, next?.permission || {});
    state.rateLimit = Object.assign(emptyState().rateLimit, next?.rateLimit || {});
    state.voice = Object.assign(emptyState().voice, next?.voice || {});
    state.config = Object.assign(emptyState().config, next?.config || {});
    state.transcript = hasOwn("transcript") && Array.isArray(next?.transcript) ? next.transcript : previousTranscript;
    if (!hasOwn("messages")) state.messages = previousMessages;
    state.unreadThreadIDs = hasOwn("unreadThreadIDs") && Array.isArray(next?.unreadThreadIDs)
      ? next.unreadThreadIDs
      : (Array.isArray(previousUnreadThreadIDs) ? previousUnreadThreadIDs : []);
    state.unreadThreadCount = hasOwn("unreadThreadCount")
      ? Math.max(0, Number(next?.unreadThreadCount) || 0)
      : state.unreadThreadIDs.length;
    state.conversationSummary = Object.assign({}, next?.conversationSummary || {});
    state.mentionFiles = Array.isArray(next?.mentionFiles) ? next.mentionFiles : [];
    state.isSearchingMentionFiles = Boolean(next?.isSearchingMentionFiles);
    state.runtimes = Array.isArray(next?.runtimes) ? next.runtimes : [];
    state.threadSearch = Object.assign(emptyState().threadSearch, next?.threadSearch || {});
    state.capabilities = Object.assign(emptyState().capabilities, next?.capabilities || {});
    state.oauthBridge = Object.assign(emptyState().oauthBridge, next?.oauthBridge || {});
    state.oauthBridge.ccSwitch = Object.assign(
      emptyState().oauthBridge.ccSwitch,
      next?.oauthBridge?.ccSwitch || {}
    );
    state.externalAgent = Object.assign(emptyState().externalAgent, next?.externalAgent || {});
    state.git = Object.assign(emptyState().git, next?.git || {});
    if (state.selectedThreadID && envMenu) {
      envMenu = null;
    }
    if (previousThreadID && previousThreadID !== state.selectedThreadID) {
      previewPanel = null;
      summaryShowAllSources = false;
      mentionContext = null;
      mentionMenuDismissed = false;
      mentionSearchQuery = null;
      clearTimeout(mentionSearchTimer);
    }
    if (!startupApplied && state.auth.isAuthenticated && (state.models || []).length) {
      startupApplied = true;
      if (startScreen === "new") {
        setTimeout(() => send("newChat"), 0);
      }
    }
    syncVoiceRuntimeFromState();
    render();
  };

  window.__nativePreviewOpened = (payload) => {
    if (!payload) return;
    if (!payload.ok) {
      previewPanel = {
        loading: false,
        error: payload.error || "无法打开预览",
        path: payload.requestedPath || payload.path || "",
        title: String(payload.requestedPath || payload.path || "预览").split("/").filter(Boolean).pop() || "预览",
        root: state.selectedThread?.cwd || "",
      };
      render();
      return;
    }
    previewPanel = {
      loading: false,
      error: "",
      path: payload.path || "",
      root: payload.root || state.selectedThread?.cwd || "",
      title: payload.title || String(payload.path || "预览").split("/").filter(Boolean).pop() || "预览",
      kind: payload.kind || "unsupported",
      content: payload.content ?? null,
      previewUrl: payload.previewUrl ?? null,
      html: payload.html ?? null,
      extension: payload.extension || "",
      language: payload.language || "",
      mimeType: payload.mimeType || "",
      fileSize: Number(payload.fileSize || 0),
    };
    summaryPanelOpen = true;
    persistSummaryPanelOpen();
    render();
  };

  window.__nativeToast = (payload) => {
    if (payload?.message) toast(payload.message, "ok");
  };

  window.__nativeActionResult = (result) => {
    if (!result) return;
    if (!result.ok) {
      if (result.action === "oauthBridgeSaveService") {
        document.querySelectorAll('[data-action="oauthBridgeSubmitEditor"]').forEach((button) => {
          button.disabled = false;
        });
      } else if (result.action === "oauthBridgeAddMapping") {
        document.querySelectorAll('[data-action="oauthBridgeSubmitMapping"]').forEach((button) => {
          button.disabled = false;
        });
      }
      toast(result.error || "操作失败", "error");
      return;
    }
    const messages = {
      installPlugin: "插件安装请求已完成",
      addMarketplace: "Marketplace 已添加",
      reloadMCP: "MCP 配置已重新加载",
      addMCP: "MCP Server 已写入专属配置",
      createProjectWithData: "本地项目已创建",
      updateProjectWithData: "项目设置已保存",
      deleteProjectConfirmed: "项目已删除",
      renameThread: "会话已重命名",
      forkThread: "已创建会话副本",
      deleteThreadConfirmed: "会话已删除",
      oauthBridgeSaveService: "桥接服务已保存",
      oauthBridgeDeleteService: "桥接服务已删除",
      oauthBridgeStartService: "桥接服务已启动",
      oauthBridgeStopService: "桥接服务已停止",
      oauthBridgeRestartService: "桥接服务已重启",
      oauthBridgeRefreshModels: "模型目录已刷新",
      oauthBridgeRefreshOAuth: "OAuth 会话已刷新",
      oauthBridgeAddMapping: "CC Switch 供应商映射已添加",
      oauthBridgeSwitchProvider: "CC Switch 供应商已切换",
    };
    toast(messages[result.action] || "操作完成", "ok");
    if (result.action === "installPlugin") {
      capDraft.pluginName = "";
      capDraft.pluginMarketplace = "";
      capDraft.pluginRemote = "";
    } else if (result.action === "addMarketplace") {
      capDraft.marketplaceSource = "";
    } else if (result.action === "addMCP") {
      capDraft.mcpName = "";
      capDraft.mcpUrl = "";
      capDraft.mcpCommand = "";
      capDraft.mcpArgs = "";
      capDraft.mcpEnv = "";
    } else if (result.action === "createProjectWithData" || result.action === "updateProjectWithData") {
      projectModal = null;
      renderModal();
    } else if (result.action === "deleteProjectConfirmed") {
      deleteProjectId = "";
      localModal = null;
      renderModal();
    } else if (result.action === "saveGlobalInstructions") {
      configDraftInstructions = null;
      renderModal();
    } else if (result.action === "renameThread") {
      renameThreadId = null;
      renameThreadName = "";
      localModal = null;
      renderModal();
    } else if (result.action === "deleteThreadConfirmed") {
      deleteThreadId = null;
      localModal = null;
      renderModal();
    } else if (result.action === "oauthBridgeSaveService") {
      oauthBridgeEditor = null;
      renderModal();
    } else if (result.action === "oauthBridgeAddMapping") {
      oauthBridgeMappingEditor = null;
      renderModal();
    } else if (result.action === "oauthBridgeDeleteService") {
      localModal = null;
      oauthBridgeDeleteId = "";
      oauthBridgeLogTarget = null;
      renderModal();
    }
    render();
  };

  function morphNode(existing, incoming) {
    if (!existing) return incoming.cloneNode(true);
    if (existing.nodeType !== incoming.nodeType ||
        existing.nodeName !== incoming.nodeName ||
        existing.namespaceURI !== incoming.namespaceURI) {
      return incoming.cloneNode(true);
    }
    if (existing.nodeType === Node.TEXT_NODE || existing.nodeType === Node.COMMENT_NODE) {
      if (existing.nodeValue !== incoming.nodeValue) existing.nodeValue = incoming.nodeValue;
      return existing;
    }
    if (existing.nodeType !== Node.ELEMENT_NODE) return existing;

    const incomingActivityKey = incoming.dataset?.activityKey || "";
    const preserveDetailsOpen = existing.tagName === "DETAILS" &&
      existing.dataset.userToggled === "1" &&
      (!incomingActivityKey || existing.dataset.activityKey === incomingActivityKey);
    const preservedDetailsOpen = preserveDetailsOpen ? existing.open : null;

    for (const attribute of Array.from(existing.attributes)) {
      if (attribute.name === "srcdoc") continue;
      if (preserveDetailsOpen && (attribute.name === "open" || attribute.name === "data-user-toggled")) continue;
      if (!incoming.hasAttribute(attribute.name)) existing.removeAttribute(attribute.name);
    }
    for (const attribute of Array.from(incoming.attributes)) {
      if (attribute.name === "srcdoc") continue;
      if (preserveDetailsOpen && attribute.name === "open") continue;
      if (existing.getAttribute(attribute.name) !== attribute.value) {
        existing.setAttribute(attribute.name, attribute.value);
      }
    }

    if (preserveDetailsOpen) {
      // Preserve a user's explicit expand/collapse while streaming updates arrive.
      existing.open = preservedDetailsOpen;
    } else if (existing.tagName === "DETAILS") {
      existing.open = incoming.hasAttribute("open");
    }

    const existingChildren = Array.from(existing.childNodes);
    const incomingChildren = Array.from(incoming.childNodes);
    const count = Math.max(existingChildren.length, incomingChildren.length);
    for (let index = 0; index < count; index += 1) {
      const oldChild = existingChildren[index];
      const newChild = incomingChildren[index];
      if (oldChild && newChild) {
        const morphed = morphNode(oldChild, newChild);
        if (morphed !== oldChild) existing.replaceChild(morphed, oldChild);
      } else if (newChild) {
        existing.appendChild(newChild.cloneNode(true));
      } else if (oldChild) {
        existing.removeChild(oldChild);
      }
    }
    return existing;
  }

  function morphHTML(root, markup) {
    if (!root) return;
    const template = document.createElement("template");
    template.innerHTML = String(markup ?? "");
    const incomingChildren = Array.from(template.content.childNodes);
    const existingChildren = Array.from(root.childNodes);
    const count = Math.max(existingChildren.length, incomingChildren.length);
    for (let index = 0; index < count; index += 1) {
      const oldChild = existingChildren[index];
      const newChild = incomingChildren[index];
      if (oldChild && newChild) {
        const morphed = morphNode(oldChild, newChild);
        if (morphed !== oldChild) root.replaceChild(morphed, oldChild);
      } else if (newChild) {
        root.appendChild(newChild.cloneNode(true));
      } else if (oldChild) {
        root.removeChild(oldChild);
      }
    }
  }

  function syncLiveDurationClock() {
    const runtime = runtimeFor(state.selectedThreadID);
    const shouldRun = !document.hidden && Boolean(state.selectedThread && runtime?.isRunning);
    if (!shouldRun) {
      if (liveDurationTimer) {
        window.clearInterval(liveDurationTimer);
        liveDurationTimer = null;
      }
      return;
    }
    if (liveDurationTimer) return;
    liveDurationTimer = window.setInterval(() => {
      const currentRuntime = runtimeFor(state.selectedThreadID);
      if (!currentRuntime?.isRunning) {
        window.clearInterval(liveDurationTimer);
        liveDurationTimer = null;
        return;
      }
      document.querySelectorAll(".cx-live-duration[data-live-start-ms]").forEach((node) => {
        const startedAtMs = Number(node.dataset.liveStartMs || 0);
        const status = node.dataset.liveStatus || "working";
        if (startedAtMs > 0) {
          node.textContent = turnActivityLabel(status, Math.max(0, Date.now() - startedAtMs));
        }
      });
    }, 1000);
  }

  function render() {
    const resolvedTheme = appearanceTheme === "system"
      ? (window.matchMedia?.("(prefers-color-scheme: light)").matches ? "light" : "dark")
      : appearanceTheme;
    document.documentElement.dataset.theme = resolvedTheme;
    if (bootSkeletonActive) {
      renderBootSkeleton();
      return;
    }
    const previousScroller = document.querySelector(".messages-scroll");
    const sameThread = state.selectedThreadID === lastRenderedThreadID &&
      state.selectedThreadID === messageScrollThreadID;
    if (Date.now() < messageScrollUserIntentUntil &&
        sameThread &&
        previousScroller?.dataset.scrollReady === "1") {
      messageScrollTop = previousScroller.scrollTop;
      const remaining = previousScroller.scrollHeight - previousScroller.scrollTop - previousScroller.clientHeight;
      messageScrollPinnedToBottom = remaining <= 48;
    }
    followBottomOnRender = Boolean(
      forceScrollToBottom ||
      !sameThread ||
      !previousScroller ||
      messageScrollPinnedToBottom
    );
    restoreScrollTop = (!followBottomOnRender && sameThread && previousScroller)
      ? messageScrollTop
      : null;
    messageScrollUserRevisionOnRender = messageScrollUserRevision;
    forceScrollToBottom = false;
    // Keep the registries across streaming renders. Copy/visualization IDs are
    // content-addressed so cached Markdown stays valid without accumulating DOM work.
    const active = document.activeElement;
    const composerWasFocused = active?.id === "composer-input";
    const selectionStart = composerWasFocused ? active.selectionStart : null;
    const selectionEnd = composerWasFocused ? active.selectionEnd : null;
    const searchWasFocused = active?.id === "thread-search-input";
    const searchSelectionStart = searchWasFocused ? active.selectionStart : null;
    const searchSelectionEnd = searchWasFocused ? active.selectionEnd : null;
    const settingsSearchWasFocused = active?.id === "settings-search-input";
    const settingsSelectionStart = settingsSearchWasFocused ? active.selectionStart : null;
    const settingsSelectionEnd = settingsSearchWasFocused ? active.selectionEnd : null;
    const dotWasFocused = active?.id === "dot-message-input";
    const dotSelectionStart = dotWasFocused ? active.selectionStart : null;
    const dotSelectionEnd = dotWasFocused ? active.selectionEnd : null;
    const oauthBridgeFieldWasFocused = Boolean(active?.id?.startsWith("oauth-bridge-field-"));
    const oauthBridgeFieldID = oauthBridgeFieldWasFocused ? active.id : "";
    const oauthBridgeFieldSelectionStart = oauthBridgeFieldWasFocused ? active.selectionStart : null;
    const oauthBridgeFieldSelectionEnd = oauthBridgeFieldWasFocused ? active.selectionEnd : null;

    const app = $("#app");
    app.classList.toggle("sidebar-collapsed", sidebarCollapsed);
    renderSidebar();
    renderBanners();
    if (state.infoMessage && state.infoMessage !== lastInfoMessage) {
      toast(state.infoMessage, "ok");
    }
    lastInfoMessage = state.infoMessage || "";
    renderMain();
    const documentFrame = document.querySelector("#preview-document-frame");
    if (documentFrame && previewPanel?.html) {
      documentFrame.srcdoc = previewPanel.html;
    }
    renderVoice();
    renderModal();
    renderPopover();
    if (localModal === "dot") {
      requestAnimationFrame(() => {
        const dotBody = document.querySelector(".dot-body");
        if (dotBody) dotBody.scrollTop = dotBody.scrollHeight;
      });
    }

    const input = $("#composer-input");
    if (input) {
      input.value = composerDraft;
      autoResize(input);
      if (composerWasFocused) {
        input.focus();
        try {
          input.setSelectionRange(selectionStart, selectionEnd);
        } catch (_) {}
      }
    }
    const searchInput = $("#thread-search-input");
    if (searchInput && searchWasFocused) {
      searchInput.focus();
      try { searchInput.setSelectionRange(searchSelectionStart, searchSelectionEnd); } catch (_) {}
    }
    const settingsSearchInput = $("#settings-search-input");
    if (settingsSearchInput && settingsSearchWasFocused) {
      settingsSearchInput.focus();
      try { settingsSearchInput.setSelectionRange(settingsSelectionStart, settingsSelectionEnd); } catch (_) {}
    }
    const dotInput = $("#dot-message-input");
    if (dotInput) {
      dotInput.value = dotDraft;
      if (dotWasFocused) {
        dotInput.focus();
        try { dotInput.setSelectionRange(dotSelectionStart, dotSelectionEnd); } catch (_) {}
      }
    }
    if (oauthBridgeFieldID) {
      const oauthBridgeInput = document.getElementById(oauthBridgeFieldID);
      if (oauthBridgeInput) {
        oauthBridgeInput.focus();
        try {
          if (Number.isInteger(oauthBridgeFieldSelectionStart) && Number.isInteger(oauthBridgeFieldSelectionEnd)) {
            oauthBridgeInput.setSelectionRange(oauthBridgeFieldSelectionStart, oauthBridgeFieldSelectionEnd);
          }
        } catch (_) {}
      }
    }
    syncNativeRouteInset();
    syncLiveDurationClock();
  }

  function renderLegacySidebar() {
    if (state.connection.isConnecting &&
        !(state.projects || []).length &&
        !(state.threads || []).length) {
      renderSidebarSkeleton();
      return;
    }
    morphHTML($("#sidebar-top"), `
      <div class="sidebar-top-row">
        <button class="product-switch" data-action="newChat" title="ChatGPT Plus · Codex">
          <span>Codex</span>
          ${icons.chevronDown}
        </button>
        <div class="sidebar-top-actions">
          <button class="icon-btn" data-action="openSearch" title="搜索会话">${icons.search}</button>
          <button class="icon-btn" data-action="toggleSidebar" title="切换侧栏">${icons.panel}</button>
        </div>
      </div>
    `);

    morphHTML($("#primary-nav"), `
      <button class="nav-item ${!nativeRoute && !state.selectedThread ? "active" : ""}" data-action="newChat">
        ${icons.compose}<span class="nav-label">新聊天</span>
      </button>
      <button class="nav-item ${nativeRoute === "openDot" ? "active" : ""}" data-action="openDot">
        ${icons.dot}<span class="nav-label">Dot</span><span class="nav-shortcut">⌘.</span>
      </button>
      <button class="nav-item ${nativeRoute === "openLibrary" ? "active" : ""}" data-action="openLibrary">
        ${icons.library}<span class="nav-label">资料空间</span>
      </button>
      <button class="nav-item ${nativeRoute === "webScheduled" ? "active" : ""}" data-action="webScheduled">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg><span class="nav-label">定时任务</span>
      </button>
      <button class="nav-item ${nativeRoute === "webPlugins" ? "active" : ""}" data-action="webPlugins">
        ${icons.plugin}<span class="nav-label">插件</span>
      </button>
      <button class="nav-item ${nativeRoute === "oauthBridge" ? "active" : ""}" data-action="oauthBridge">
        ${icons.oauthBridge}<span class="nav-label">OAuth 桥接</span>
      </button>
      <button class="nav-item" data-action="openMore">
        ${icons.more}<span class="nav-label">更多</span>
      </button>
    `);

    const projects = orderedProjects();
    const groups = state.threadGroups || [];
    const groupedThreadIDs = new Set();

    let projectsHtml = `
      <div class="sidebar-section">
        <div class="section-header">
          <button class="section-title-button" data-action="toggleProjectsSection" aria-expanded="${sidebarProjectCollapsed ? "false" : "true"}">
            <span>项目</span>
            ${sidebarProjectCollapsed ? icons.chevronRight : icons.chevronDown}
          </button>
          <span class="section-spacer"></span>
          <button class="section-action" data-action="createProject" title="新建项目">${icons.plus}</button>
        </div>
    `;

    if (!projects.length) {
      projectsHtml += `<div class="empty-sidebar">没有项目</div>`;
    } else {
      for (const project of projects) {
        const group = groups.find((g) => g.isProject && g.projectID === project.id);
        const projectThreads = group?.threads || [];
        const pinned = isProjectPinned(project.id);
        projectThreads.forEach((thread) => groupedThreadIDs.add(thread.id));
        if (sidebarProjectCollapsed) continue;
        projectsHtml += `
          <div class="project-block">
            <div class="project-row ${state.selectedProjectID === project.id ? "selected" : ""}" data-action="selectProject" data-project-id="${escAttr(project.id)}" data-pinned="${pinned ? "1" : "0"}" title="${escAttr(project.primaryRoot || project.roots?.join("\n") || project.name)}">
              ${icons.folder}
              <span class="project-name">${esc(project.name)}</span>
              <div class="project-actions">
                <button class="project-action project-new-thread" data-action="createThreadInProject" data-project-id="${escAttr(project.id)}" title="在项目中新建会话">${icons.compose}</button>
                <button class="project-action project-more" data-action="openProjectMenu" data-project-id="${escAttr(project.id)}" title="项目操作">···</button>
              </div>
            </div>
            <div class="project-thread-list">
              ${projectThreads.length ? projectThreads.map((thread) => renderThreadRow(thread, true)).join("") : '<div class="project-empty">暂无会话</div>'}
            </div>
          </div>
        `;
      }
    }
    projectsHtml += `</div>`;

    const recentThreads = (state.threads || []).filter((thread) => !groupedThreadIDs.has(thread.id));
    let recentHtml = `
      <div class="sidebar-section">
        <div class="section-header">
          <button class="section-title-button" data-action="toggleRecentSection" aria-expanded="${sidebarRecentCollapsed ? "false" : "true"}">
            <span>最近</span>
            ${sidebarRecentCollapsed ? icons.chevronRight : icons.chevronDown}
          </button>
          <span class="section-spacer"></span>
          <button class="section-action" data-action="openRecentMenu" title="会话侧边栏选项">···</button>
        </div>
        ${sidebarRecentCollapsed ? "" : (recentThreads.length ? recentThreads.map((thread) => renderThreadRow(thread, false)).join("") : '<div class="empty-sidebar">欢迎使用 ChatGPT</div>')}
      </div>
    `;

    morphHTML($("#sidebar-scroll"), projectsHtml + recentHtml);

    const accountName = state.auth.name || state.auth.email || (state.auth.isAuthenticated ? "ChatGPT Plus" : "未登录");
    const plan = planLabel();
    const limit = state.rateLimit || {};
    const primaryWindow = limit.primary || null;
    const secondaryWindow = limit.secondary || null;
    const legacyWindow = limit.available ? {
      usedPercent: Number(limit.usedPercent ?? (100 - Number(limit.remainingPercent ?? 100))),
      windowDurationMins: limit.windowDurationMins,
      resetsAt: limit.resetsAt,
    } : null;
    const meter = quotaMeterWindows(limit);
    const remaining = meter.fiveHour ? meter.fiveHourRemaining : (meter.weekly ? meter.weeklyRemaining : Math.max(0, Math.min(100, Number(limit.remainingPercent ?? 100))));
    const weeklyText = limit.available
      ? [
          meter.fiveHour ? `5 小时 · 剩余 ${meter.fiveHourRemaining}%` : "",
          meter.weekly ? `每周 · 剩余 ${meter.weeklyRemaining}%` : "",
        ].filter(Boolean).join("，") || `当前周期 · 剩余 ${remaining}%`
      : (state.auth.isAuthenticated ? (limit.isRefreshing ? "套餐额度 · 读取中" : "套餐额度 · 查看详情") : "");
    const quotaRows = [];
    const pushQuotaRow = (window) => {
      if (!window) return;
      quotaRows.push(`
        <div class="quota-menu-row" data-quota-tooltip="${escAttr(formatResetCountdown(window.resetsAt))}">
          <span>${esc(quotaWindowLabel(window, false))}</span>
          <span>剩余 ${quotaWindowRemaining(window)}%</span>
        </div>
      `);
    };
    if (meter.fiveHour) pushQuotaRow(meter.fiveHour);
    if (meter.weekly && meter.weekly !== meter.fiveHour) pushQuotaRow(meter.weekly);
    if (!quotaRows.length && primaryWindow) pushQuotaRow(primaryWindow);
    if (!quotaRows.length && secondaryWindow) pushQuotaRow(secondaryWindow);
    if (!quotaRows.length) pushQuotaRow(legacyWindow);
    if (limit.available) {
      const creditValue = limit.creditsUnlimited ? "无限" : String(limit.creditsBalance ?? "0");
      quotaRows.push(`
        <div class="quota-menu-row quota-menu-row-wide" data-quota-tooltip="达到套餐使用上限后，你仍可使用额度继续工作。">
          <span>额度</span>
          <span>额度： ${esc(creditValue)}</span>
        </div>
      `);
    }
    if (Number(limit.resetCreditsAvailableCount || 0) > 0) {
      quotaRows.push(`
        <div class="quota-menu-row">
          <span>重置额度</span>
          <span>${Number(limit.resetCreditsAvailableCount)} 个可用</span>
        </div>
      `);
    }
    const quotaAvailable = Boolean(limit.available);
    const quotaHtml = state.auth.isAuthenticated ? `
      <div class="account-quota-wrap ${quotaLocked ? "menu-open" : ""}">
        ${quotaTooltipMarkup(limit)}
        <button class="quota-gauge ${limit.available ? "" : "unavailable"}" data-action="toggleQuotaPopover" title="${escAttr(weeklyText)}" aria-label="${escAttr(weeklyText)}">
          ${quotaGaugeMarkup(limit)}
        </button>
        <div class="quota-menu" role="menu" title="${escAttr(limit.error || "")}">
          <div class="quota-menu-source">额度来源：你的 ${esc(plan)} 套餐</div>
          <div class="quota-menu-divider"></div>
          ${!quotaAvailable && limit.isRefreshing ? `
            <div class="quota-menu-skeleton" aria-label="正在读取额度">
              <div class="quota-menu-row">${skeletonLine("116px", 14)}${skeletonLine("60px", 14)}</div>
              <div class="quota-menu-row">${skeletonLine("88px", 14)}${skeletonLine("60px", 14)}</div>
              <div class="quota-menu-row">${skeletonLine("52px", 14)}${skeletonLine("68px", 14)}</div>
            </div>
          ` : quotaAvailable ? quotaRows.join("") : `
            ${limit.error ? `<div class="quota-menu-unavailable-copy">${esc(quotaUnavailableSummary(limit))}</div>` : ""}
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="${escAttr(quotaUnavailableSummary(limit))}"><span>5 小时用量上限</span><span>不可用</span></div>
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="${escAttr(quotaUnavailableSummary(limit))}"><span>每周限额</span><span>不可用</span></div>
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="达到套餐使用上限后，你仍可使用额度继续工作。"><span>额度</span><span>额度：0</span></div>
            <button class="quota-manage-link quota-menu-row" role="menuitem" data-action="openChatGPTWebSession">
              <span>连接 ChatGPT 网页会话</span>
            </button>
          `}
          <div class="quota-menu-divider"></div>
          <button class="quota-manage-link quota-menu-row" role="menuitem" data-action="openUsageSettings">
            <span>管理用量</span>
          </button>
        </div>
      </div>
    ` : "";
    morphHTML($("#sidebar-footer"), `
      <div class="account-row">
        <button class="account-identity ${accountMenu ? "open" : ""}" data-action="toggleAccountMenu" title="账户操作">
          ${currentAvatarMarkup()}
          <div class="account-copy">
            <div class="account-name">${esc(accountName)}</div>
            <div class="account-plan">${esc(plan)}</div>
          </div>
        </button>
        ${quotaHtml}
      </div>
    `);
  }

  function isThreadUnread(thread) {
    return Boolean(thread?.hasUnreadTurn) || (Array.isArray(state.unreadThreadIDs) && state.unreadThreadIDs.includes(thread?.id));
  }

  function unreadThreadCount() {
    const explicit = Number(state.unreadThreadCount);
    return Number.isFinite(explicit) && explicit >= 0 ? explicit : (state.unreadThreadIDs || []).length;
  }

  function renderLegacyThreadRow(thread, isProjectThread) {
    const selected = state.selectedThreadID === thread.id;
    const runtime = runtimeFor(thread.id);
    const running = Boolean(runtime?.isRunning);
    const unread = isThreadUnread(thread);
    const failed = !running && (runtime?.terminalStatus === "failed" || runtime?.statusText === "执行失败");
    const statusIndicator = running
      ? '<span class="thread-status-indicator running" title="执行中" aria-label="执行中" role="status"><span class="thread-status-spinner" aria-hidden="true"></span></span>'
      : (failed
        ? '<span class="thread-status-indicator failed" title="执行失败" aria-label="执行失败" role="status"></span>'
        : (unread
          ? '<span class="thread-status-indicator unread" title="已完成未读" aria-label="已完成未读" role="status"></span>'
          : ""));
    return `
      <div class="thread-row-wrap ${selected ? "selected" : ""} ${unread ? "unread" : ""} ${running ? "status-running" : ""} ${failed ? "status-failed" : ""} ${!running && !failed && unread ? "status-unread" : ""}">
        <button class="thread-row ${isProjectThread ? "project-thread" : ""} ${selected ? "selected" : ""} ${running ? "running" : ""} ${unread ? "unread" : ""}" data-action="selectThread" data-thread-id="${escAttr(thread.id)}">
          <div class="thread-title">${esc(sessionTitle(thread))}</div>
        </button>
        ${statusIndicator}
        <button class="thread-more-btn" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" title="会话操作" aria-label="会话操作">···</button>
      </div>
    `;
  }

  function renderBanners() {
    const parts = [];
    if (state.errorMessage) {
      parts.push(`
        <div class="banner error">
          ${icons.alert}
          <div class="banner-text">${esc(state.errorMessage)}</div>
          <button class="banner-close" data-action="dismissError">${icons.x}</button>
        </div>
      `);
    }
    morphHTML($("#banners"), parts.join(""));
  }

  function skeletonLine(width = "100%", height = 12, extraClass = "") {
    return `<span class="skeleton skeleton-line ${extraClass}" style="width:${width};height:${height}px"></span>`;
  }

  function renderSidebarSkeleton() {
    $("#sidebar-top").innerHTML = `
      <div class="sidebar-top-row">
        <span class="skeleton skeleton-brand"></span>
        <div class="sidebar-top-actions">
          <span class="skeleton skeleton-circle"></span>
          <span class="skeleton skeleton-circle"></span>
        </div>
      </div>
    `;
    $("#primary-nav").innerHTML = Array.from({ length: 4 }, (_, index) => `
      <div class="skeleton skeleton-nav-row" style="width:${index === 0 ? "96%" : "82%"}"></div>
    `).join("");
    $("#sidebar-scroll").innerHTML = `
      <div class="sidebar-section skeleton-section">
        ${skeletonLine("42px", 13)}
        <div class="skeleton-project-row">
          <span class="skeleton skeleton-icon"></span>
          ${skeletonLine("116px", 13)}
        </div>
        <div class="skeleton-thread-row">
          ${skeletonLine("72%", 13)}
        </div>
        <div class="skeleton-thread-row">
          ${skeletonLine("56%", 13)}
        </div>
      </div>
      <div class="sidebar-section skeleton-section">
        ${skeletonLine("38px", 13)}
        <div class="skeleton-thread-row">${skeletonLine("68%", 13)}</div>
        <div class="skeleton-thread-row">${skeletonLine("48%", 13)}</div>
      </div>
    `;
    $("#sidebar-footer").innerHTML = `
      <div class="account-row skeleton-account-row">
        <span class="skeleton skeleton-avatar"></span>
        <div class="skeleton-account-copy">
          ${skeletonLine("72px", 13)}
          ${skeletonLine("36px", 11)}
        </div>
        <span class="skeleton skeleton-circle"></span>
      </div>
    `;
  }

  function renderMessageSkeletonRows() {
    return `
      <div class="skeleton-message-row user">
        <div class="skeleton skeleton-user-bubble"></div>
      </div>
      <div class="skeleton-assistant-block">
        ${skeletonLine("76px", 12)}
        ${skeletonLine("94%", 15)}
        ${skeletonLine("86%", 15)}
        ${skeletonLine("62%", 15)}
      </div>
      <div class="skeleton skeleton-activity-block"></div>
      <div class="skeleton-assistant-block">
        ${skeletonLine("76px", 12)}
        ${skeletonLine("90%", 15)}
        ${skeletonLine("78%", 15)}
      </div>
      <div class="skeleton-message-row user">
        <div class="skeleton skeleton-user-bubble" style="width:44%;height:48px"></div>
      </div>
    `;
  }

  function renderTaskPanelSkeleton() {
    return `
      <aside class="task-panel right-panel skeleton-task-panel" style="width:${summaryPanelWidth}px" aria-hidden="true">
        <div class="right-panel-header">
          <div>${skeletonLine("72px", 15)}${skeletonLine("112px", 11)}</div>
          <span class="skeleton skeleton-circle"></span>
        </div>
        <div class="right-panel-scroll">
          ${skeletonLine("44px", 11)}
          <div class="skeleton skeleton-task-card"></div>
          ${skeletonLine("64px", 13)}
          ${Array.from({ length: 4 }, () => `
            <div class="skeleton-task-row">
              <span class="skeleton skeleton-task-dot"></span>
              <div class="skeleton-task-copy">
                ${skeletonLine("36%", 10)}
                ${skeletonLine("88%", 13)}
                ${skeletonLine("66%", 11)}
              </div>
            </div>
          `).join("")}
        </div>
      </aside>
    `;
  }

  function renderComposerSkeleton(showEnvironmentBar = false) {
    return `
      <div class="composer-stack ${showEnvironmentBar ? "new-chat-composer" : "conversation-composer-stack"} skeleton-composer" aria-hidden="true">
        ${showEnvironmentBar ? '<div class="skeleton skeleton-env-bar new-chat-environment-skeleton"></div>' : ""}
        <div class="skeleton skeleton-composer-card">
          ${skeletonLine("26%", 15)}
          <span style="flex:1"></span>
          ${Array.from({ length: 4 }, () => '<span class="skeleton skeleton-control"></span>').join("")}
        </div>
      </div>
    `;
  }

  function renderConversationSkeleton() {
    return `
      <section class="conversation-view skeleton-conversation" aria-label="正在加载会话">
        <header class="conversation-header skeleton-conversation-header">
          <div class="conversation-header-top">
            ${skeletonLine("210px", 18)}
          </div>
        </header>
        <div class="conversation-body">
          <div class="conversation-main">
            <div class="messages-scroll">
              <div class="messages-inner skeleton-messages-inner">${renderMessageSkeletonRows()}</div>
            </div>
            <div class="conversation-composer">${renderComposerSkeleton()}</div>
          </div>
          ${renderTaskPanelSkeleton()}
        </div>
      </section>
    `;
  }

  function renderHomeSkeleton() {
    return `
      <section class="home-view skeleton-home" aria-label="正在加载">
        <div class="home-hero">
          <span class="skeleton skeleton-hero-mark"></span>
          ${skeletonLine("250px", 28)}
        </div>
        <div class="composer-area">${renderComposerSkeleton()}</div>
      </section>
    `;
  }

  function renderSettingsSkeleton() {
    return `
      <div class="settings-skeleton" aria-label="正在加载设置">
        ${Array.from({ length: 2 }, (_, sectionIndex) => `
          <div class="settings-skeleton-section">
            ${skeletonLine(sectionIndex === 0 ? "74px" : "96px", 14)}
            ${Array.from({ length: sectionIndex === 0 ? 3 : 2 }, (_, rowIndex) => `
              <div class="settings-skeleton-row">
                <div class="settings-skeleton-copy">
                  ${skeletonLine(`${rowIndex % 2 ? "42%" : "56%"}`, 14)}
                  ${skeletonLine("86%", 12)}
                </div>
                <span class="skeleton skeleton-settings-control"></span>
              </div>
            `).join("")}
          </div>
        `).join("")}
      </div>
    `;
  }

  function renderCapabilitySkeleton() {
    return `
      <div class="capability-skeleton" aria-label="正在加载">
        ${Array.from({ length: 4 }, (_, index) => `
          <div class="capability-skeleton-row">
            <div class="capability-skeleton-copy">
              ${skeletonLine(index % 2 ? "38%" : "48%", 14)}
              ${skeletonLine("86%", 12)}
              ${skeletonLine("62%", 11)}
            </div>
            <span class="skeleton skeleton-settings-control"></span>
          </div>
        `).join("")}
      </div>
    `;
  }

  function renderDotSkeleton() {
    return `
      <div class="dot-skeleton-list" aria-label="正在连接 Dot">
        ${Array.from({ length: 4 }, (_, index) => `<span class="skeleton skeleton-dot-bubble" style="width:${index % 2 ? "58%" : "72%"}"></span>`).join("")}
      </div>
    `;
  }

  function nativeRouteItemDate(value) {
    const numeric = Number(value || 0);
    const date = Number.isFinite(numeric) && numeric > 0
      ? new Date(numeric > 100000000000 ? numeric : numeric * 1000)
      : (value ? new Date(value) : null);
    if (!date || Number.isNaN(date.getTime())) return "";
    return `${date.getMonth() + 1}月${date.getDate()}日 ${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;
  }

  function renderNativeRouteError(message, route) {
    return `
      <div class="native-route-error">
        ${icons.alert}
        <div>
          <div class="native-route-error-title">暂时无法加载</div>
          <div class="native-route-error-copy">${esc(message || "请稍后重试")}</div>
          <div class="native-route-error-actions">
            <button class="ghost-btn" data-action="refreshNativeRoute" data-route="${escAttr(route)}">重试</button>
            <button class="ghost-btn" data-action="openChatGPTWebSession">连接 ChatGPT 网页会话</button>
          </div>
        </div>
      </div>
    `;
  }

  function renderDotSetupNotice() {
    return `
      <div class="native-route-notice">
        ${icons.dot}
        <div>
          <div class="native-route-notice-title">尚未创建 Dot</div>
          <div class="native-route-notice-copy">当前 ChatGPT 账号已登录，但 Dot 列表为空。请先在 ChatGPT 网页版完成 Dot 开通，再回到这里点击刷新。</div>
          <div class="native-route-notice-actions">
            <button class="ghost-btn" data-action="refreshDot">刷新</button>
            <button class="ghost-btn" data-action="openDotWeb">在 ChatGPT 网页版开通</button>
          </div>
        </div>
      </div>
    `;
  }

  function renderNativeRouteSkeleton(rows = 6) {
    return `<div class="native-route-list native-route-skeleton" aria-label="正在加载">
      ${Array.from({ length: rows }, (_, index) => `
        <div class="native-route-row skeleton-row">
          <span class="skeleton skeleton-route-icon"></span>
          <div class="native-route-row-copy">
            ${skeletonLine(index % 3 === 0 ? "38%" : "54%", 14)}
            ${skeletonLine(index % 2 ? "64%" : "76%", 11)}
          </div>
        </div>`).join("")}
    </div>`;
  }

  function pluginItemsFromHome(home) {
    const groups = [];
    const addUnique = (value) => {
      if (!value) return;
      if (Array.isArray(value)) value.forEach(addUnique);
      else if (Array.isArray(value.items)) value.items.forEach(addUnique);
      else if (Array.isArray(value.plugins)) value.plugins.forEach(addUnique);
      else if (value.id || value.plugin_id || value.slug) groups.push(value);
    };
    if (home && typeof home === "object") {
      for (const key of ["featured", "recommended", "popular", "categories", "sections", "items", "plugins"]) addUnique(home[key]);
    }
    const seen = new Set();
    return groups.filter((item) => {
      const id = String(item.id || item.plugin_id || item.slug || item.name || "");
      if (!id || seen.has(id)) return false;
      seen.add(id);
      return true;
    });
  }

  function renderNativeDotPage() {
    const dot = state.dot || {};
    const messages = dot.messages || [];
    return `
      <section class="native-route-page dot-native-page">
        <header class="native-route-header">
          <div class="native-route-heading">
            <span class="native-route-icon">${icons.dot}</span>
            <div><h1>Dot</h1><p>${esc(dot.profileName || "与你的 ChatGPT Dot 对话")}</p></div>
          </div>
          <div class="native-route-header-actions">
            <button class="icon-btn" data-action="refreshDot" title="刷新 Dot">${icons.refresh}</button>
          </div>
        </header>
        <div class="native-dot-scroll">
          ${dot.needsSetup ? renderDotSetupNotice() : (dot.error ? renderNativeRouteError(dot.error, "openDot") : "")}
          ${dot.isLoading && !messages.length ? renderDotSkeleton() : ""}
          ${messages.length ? `<div class="dot-message-list native-dot-messages">${messages.map((message) => `
            <div class="dot-message ${message.isOwn ? "own" : ""}">
              <div class="dot-message-author">${esc(message.author || "Dot")}</div>
              <div class="dot-message-bubble">${esc(message.text || "")}</div>
            </div>`).join("")}</div>` : (!dot.isLoading && !dot.error && !dot.needsSetup ? '<div class="native-route-empty">还没有 Dot 消息</div>' : "")}
        </div>
        <div class="native-dot-composer dot-composer">
          <textarea id="dot-message-input" class="dot-input" placeholder="${dot.needsSetup ? "请先在 ChatGPT 网页版创建 Dot…" : "给 Dot 发消息…"}" ${dot.isSending || !dot.isLoaded ? "disabled" : ""}>${esc(dotDraft)}</textarea>
          <button class="send-btn" data-action="sendDotMessage" ${dot.isSending || !dot.isLoaded ? "disabled" : ""}>${icons.send}</button>
        </div>
      </section>
    `;
  }

  function renderNativeLibraryPage() {
    const data = nativeRouteData.openLibrary;
    return `
      <section class="native-route-page">
        <header class="native-route-header">
          <div class="native-route-heading">
            <span class="native-route-icon">${icons.library}</span>
            <div><h1>资料空间</h1><p>ChatGPT 云端文件、图片与生成资料</p></div>
          </div>
          <div class="native-route-header-actions">
            <form class="native-route-search" data-route-search="openLibrary">
              ${icons.search}<input id="library-query-input" value="${escAttr(libraryQueryDraft)}" placeholder="搜索资料" />
            </form>
            <button class="icon-btn" data-action="refreshNativeRoute" data-route="openLibrary" title="刷新资料空间">${icons.refresh}</button>
          </div>
        </header>
        <div class="native-route-content">
          ${data.loading && !data.items.length ? renderNativeRouteSkeleton(7) : ""}
          ${data.error && !data.items.length ? renderNativeRouteError(data.error, "openLibrary") : ""}
          ${!data.loading && !data.error && !data.items.length ? '<div class="native-route-empty">资料空间为空</div>' : ""}
          ${data.items.length ? `<div class="native-route-list">${data.items.map((item) => {
            const kind = String(item.library_artifact_type || item.kind || item.type || "file");
            const title = item.name || item.title || item.filename || item.file_name || "未命名资料";
            const date = nativeRouteItemDate(item.updated_at || item.created_at || item.modified_at);
            const meta = [kind, date].filter(Boolean).join(" · ");
            return `<div class="native-route-row">
              <span class="native-route-row-icon">${kind.includes("image") ? icons.image : (kind.includes("site") ? icons.code : icons.file)}</span>
              <div class="native-route-row-copy"><div class="native-route-row-title">${esc(title)}</div><div class="native-route-row-meta">${esc(meta)}</div></div>
              <span class="native-route-row-badge">${kind.includes("image") ? "图片" : (kind.includes("site") ? "站点" : "文件")}</span>
            </div>`;
          }).join("")}</div>` : ""}
        </div>
      </section>
    `;
  }

  function renderNativeScheduledPage() {
    const data = nativeRouteData.webScheduled;
    return `
      <section class="native-route-page">
        <header class="native-route-header">
          <div class="native-route-heading">
            <span class="native-route-icon">${icons.bolt}</span>
            <div><h1>定时任务</h1><p>管理 ChatGPT 云端计划任务与运行状态</p></div>
          </div>
          <div class="native-route-header-actions">
            <button class="primary-btn compact" data-action="toggleNativeScheduledForm">${icons.plus}<span>新建任务</span></button>
            <button class="icon-btn" data-action="refreshNativeRoute" data-route="webScheduled" title="刷新定时任务">${icons.refresh}</button>
          </div>
        </header>
        <div class="native-route-content">
          ${data.creating ? `<form class="native-inline-form" data-native-form="scheduled">
            <input id="scheduled-title-input" placeholder="任务名称" value="${escAttr(scheduledDraft.title)}" />
            <input id="scheduled-schedule-input" placeholder="计划（例如 0 9 * * *）" value="${escAttr(scheduledDraft.schedule)}" />
            <textarea id="scheduled-prompt-input" placeholder="任务提示词">${esc(scheduledDraft.prompt)}</textarea>
            <div class="native-inline-form-actions"><button type="button" class="ghost-btn" data-action="toggleNativeScheduledForm">取消</button><button type="submit" class="primary-btn compact">创建任务</button></div>
          </form>` : ""}
          ${data.loading && !data.items.length ? renderNativeRouteSkeleton(6) : ""}
          ${data.error && !data.items.length ? renderNativeRouteError(data.error, "webScheduled") : ""}
          ${!data.loading && !data.error && !data.items.length ? '<div class="native-route-empty">还没有定时任务</div>' : ""}
          ${data.items.length ? `<div class="native-route-list">${data.items.map((item) => {
            const id = String(item.id || item.jawbone_id || "");
            const enabled = Boolean(item.is_enabled ?? item.isEnabled ?? item.enabled);
            const title = item.title || item.name || item.prompt?.slice(0, 48) || "未命名任务";
            const schedule = item.schedule || item.cron || "未设置计划";
            return `<div class="native-route-row scheduled-row">
              <span class="native-route-row-icon">${icons.bolt}</span>
              <div class="native-route-row-copy"><div class="native-route-row-title">${esc(title)}</div><div class="native-route-row-meta">${esc(schedule)}</div></div>
              <button class="native-toggle ${enabled ? "on" : ""}" data-action="toggleScheduledTask" data-task-id="${escAttr(id)}" data-enabled="${enabled ? "false" : "true"}" aria-label="${enabled ? "暂停任务" : "启用任务"}"><span></span></button>
              <button class="icon-btn danger" data-action="deleteScheduledTask" data-task-id="${escAttr(id)}" title="删除任务">${icons.x}</button>
            </div>`;
          }).join("")}</div>` : ""}
        </div>
      </section>
    `;
  }

  function renderNativePluginsPage() {
    const data = nativeRouteData.webPlugins;
    const catalog = pluginItemsFromHome(data.home);
    const installedIDs = new Set(data.installed.map((item) => String(item.id || item.plugin_id || item.slug || "")));
    const catalogRows = catalog.map((item) => {
      const id = String(item.id || item.plugin_id || item.slug || item.name || "");
      const title = item.name || item.title || item.display_name || "未命名插件";
      const description = item.description || item.summary || item.tagline || "";
      const installed = installedIDs.has(id) || Boolean(item.installed || item.is_installed);
      return `<div class="native-plugin-card">
        <div class="native-plugin-icon">${icons.plugin}</div>
        <div class="native-plugin-copy"><div class="native-plugin-title">${esc(title)}</div><p>${esc(description)}</p></div>
        <button class="ghost-btn compact" data-action="${installed ? "uninstallWebPlugin" : "installWebPlugin"}" data-plugin-id="${escAttr(id)}">${installed ? "卸载" : "安装"}</button>
      </div>`;
    }).join("");
    return `
      <section class="native-route-page">
        <header class="native-route-header">
          <div class="native-route-heading">
            <span class="native-route-icon">${icons.plugin}</span>
            <div><h1>插件</h1><p>ChatGPT 插件目录与你已安装的插件</p></div>
          </div>
          <div class="native-route-header-actions">
            <form class="native-route-search" data-route-search="webPlugins">${icons.search}<input id="plugin-query-input" value="${escAttr(pluginQueryDraft)}" placeholder="搜索插件" /></form>
            <button class="icon-btn" data-action="refreshNativeRoute" data-route="webPlugins" title="刷新插件">${icons.refresh}</button>
          </div>
        </header>
        <div class="native-route-content">
          ${data.loading && !catalog.length ? renderNativeRouteSkeleton(6) : ""}
          ${data.error && !catalog.length ? renderNativeRouteError(data.error, "webPlugins") : ""}
          ${!data.loading && !data.error && !catalog.length ? '<div class="native-route-empty">没有找到插件</div>' : ""}
          ${catalogRows ? `<div class="native-plugin-grid">${catalogRows}</div>` : ""}
          ${data.installed.length ? `<div class="native-route-section-title">已安装</div><div class="native-route-list">${data.installed.map((item) => {
            const id = String(item.id || item.plugin_id || item.slug || "");
            const title = item.name || item.title || item.display_name || "未命名插件";
            return `<div class="native-route-row"><span class="native-route-row-icon">${icons.plugin}</span><div class="native-route-row-copy"><div class="native-route-row-title">${esc(title)}</div></div><button class="ghost-btn compact" data-action="uninstallWebPlugin" data-plugin-id="${escAttr(id)}">卸载</button></div>`;
          }).join("")}</div>` : ""}
        </div>
      </section>
    `;
  }

  function oauthBridgeTime(value) {
    const numeric = Number(value || 0);
    if (!Number.isFinite(numeric) || numeric <= 0) return "未获取";
    const milliseconds = numeric > 100000000000 ? numeric : numeric * 1000;
    const date = new Date(milliseconds);
    if (Number.isNaN(date.getTime())) return "未获取";
    const pad = (part) => String(part).padStart(2, "0");
    return `${date.getMonth() + 1}月${date.getDate()}日 ${pad(date.getHours())}:${pad(date.getMinutes())}`;
  }

  function oauthBridgeRemaining(value) {
    const numeric = Number(value || 0);
    if (!Number.isFinite(numeric) || numeric <= 0) return "";
    const milliseconds = numeric > 100000000000 ? numeric : numeric * 1000;
    const seconds = Math.floor((milliseconds - Date.now()) / 1000);
    if (seconds <= 0) return "已过期";
    if (seconds >= 3600) {
      const hours = Math.floor(seconds / 3600);
      const minutes = Math.floor((seconds % 3600) / 60);
      return `${hours} 小时 ${minutes} 分钟后`;
    }
    return `${Math.max(1, Math.floor(seconds / 60))} 分钟后`;
  }

  function oauthBridgeStatusTone(service) {
    if (service.running && service.authenticated) return "success";
    if (service.running) return "warning";
    return "neutral";
  }

  function oauthBridgeAppTypeLabel(appType) {
    switch (String(appType || "codex")) {
      case "claude": return "Claude Code";
      case "claude-desktop": return "Claude Desktop";
      case "codex": return "Codex";
      case "gemini": return "Gemini";
      case "grokbuild": return "Grok Build";
      case "opencode": return "OpenCode";
      case "openclaw": return "OpenClaw";
      case "hermes": return "Hermes";
      case "pi": return "Pi";
      case "mcode": return "MiniMax Code";
      case "kimi": return "Kimi Code";
      case "dsh": return "DeepSeek Harness";
      case "agy": return "Antigravity";
      case "omp": return "Oh My Pi";
      case "copilot": return "Copilot CLI";
      case "workbuddy": return "WorkBuddy";
      case "codebuddy": return "CodeBuddy CLI";
      case "zcode": return "ZCode";
      case "qoder": return "Qoder CLI";
      default: return "Codex";
    }
  }

  function oauthBridgeRandomKey() {
    const bytes = new Uint8Array(8);
    if (window.crypto?.getRandomValues) {
      window.crypto.getRandomValues(bytes);
    } else {
      for (let index = 0; index < bytes.length; index += 1) bytes[index] = Math.floor(Math.random() * 256);
    }
    return `local-chatgpt-plus-oauth-${Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("")}`;
  }

  function oauthBridgeDefaultEditor() {
    const bridge = state.oauthBridge || {};
    const services = bridge.services || [];
    const template = services[0] || {};
    const usedPorts = new Set([
      Number(bridge.ccSwitch?.proxyPort || 15721),
      ...services.map((service) => Number(service.port)).filter((port) => Number.isFinite(port)),
    ]);
    let port = 15722;
    while (usedPorts.has(port) || port === 15721) port += 1;
    let name = "ChatGPT Plus OAuth";
    let suffix = 2;
    const existingNames = new Set(services.map((service) => service.name).filter(Boolean));
    while (existingNames.has(name)) {
      name = `ChatGPT Plus OAuth ${suffix}`;
      suffix += 1;
    }
    return {
      mode: "add",
      serviceId: "",
      name,
      host: "127.0.0.1",
      port: String(port),
      apiKey: oauthBridgeRandomKey(),
      apiKeyHint: "",
      nodePath: template.nodePath || "",
      scriptPath: template.scriptPath || "",
      autoStart: true,
      defaultModel: template.defaultModel || "gpt-6.3-astra",
      upstreamBaseUrl: template.upstreamBaseUrl || "https://api.openai.com/v1",
      launchAgentLabel: "",
      stdoutPath: "",
      stderrPath: "",
    };
  }

  function oauthBridgeEditorFromService(service) {
    return {
      mode: "edit",
      serviceId: service.id,
      name: service.name || "",
      host: service.host || "127.0.0.1",
      port: String(service.port || ""),
      apiKey: "",
      apiKeyHint: service.apiKeyHint || "",
      nodePath: service.nodePath || "",
      scriptPath: service.scriptPath || "",
      autoStart: Boolean(service.autoStart),
      defaultModel: service.defaultModel || "gpt-6.3-astra",
      upstreamBaseUrl: service.upstreamBaseUrl || "https://api.openai.com/v1",
      launchAgentLabel: service.launchAgentLabel || "",
      stdoutPath: service.stdoutPath || "",
      stderrPath: service.stderrPath || "",
    };
  }

  function renderOAuthBridgeOverview(data) {
    const auth = state.auth || {};
    const services = data.services || [];
    const authenticatedServices = services.filter((service) => service.authenticated);
    const runningServices = services.filter((service) => service.running);
    const primaryService = authenticatedServices[0] || services[0] || null;
    const ccSwitch = data.ccSwitch || {};
    const apps = data.apps || [];
    const activeApps = apps.filter((app) => (app.providers || []).length);
    const currentApps = activeApps.filter((app) => app.currentProviderName);
    const currentSummary = currentApps.slice(0, 2).map((app) => `${app.appLabel} · ${app.currentProviderName}`).join(" / ");
    const modelCount = new Set(services.flatMap((service) => (service.models || []).map((model) => model.model))).size;
    const accountName = auth.email || auth.name || primaryService?.oauthEmail || primaryService?.oauthName || "未登录 ChatGPT";
    const plan = auth.planType || primaryService?.oauthPlanType || "";
    const expiresAt = primaryService?.oauthExpiresAt || null;
    const expiresText = expiresAt ? `${oauthBridgeTime(expiresAt)}（${oauthBridgeRemaining(expiresAt)}）` : "未获取到期时间";
    return `
      <div class="oauth-bridge-overview-grid">
        <section class="oauth-bridge-overview-card">
          <div class="oauth-bridge-overview-title">${icons.user}<span>ChatGPT OAuth</span></div>
          <div class="oauth-bridge-overview-main">${esc(accountName)}</div>
          <div class="oauth-bridge-overview-meta">${esc(auth.statusText || (auth.isAuthenticated ? "已登录" : "未登录"))}${plan ? `，${esc(plan)}` : ""}</div>
          <div class="oauth-bridge-overview-line">
            <span class="oauth-bridge-badge ${authenticatedServices.length ? "success" : "warning"}">桥接 OAuth ${authenticatedServices.length}/${services.length || 0} 可用</span>
            <span class="oauth-bridge-muted">${esc(expiresText)}</span>
          </div>
          <div class="oauth-bridge-overview-actions">
            <button class="ghost-btn compact" data-action="oauthBridgeReauthorize" ${auth.isSigningIn ? "disabled" : ""}>${auth.isSigningIn ? "正在授权…" : "重新授权 OAuth"}</button>
          </div>
        </section>
        <section class="oauth-bridge-overview-card">
          <div class="oauth-bridge-overview-title">${icons.oauthBridge}<span>桥接服务</span></div>
          <div class="oauth-bridge-overview-main">${runningServices.length} / ${services.length} 运行中</div>
          <div class="oauth-bridge-overview-meta">${modelCount} 个模型已缓存到管理目录</div>
          <div class="oauth-bridge-overview-line">
            <span class="oauth-bridge-badge ${runningServices.length ? "success" : "neutral"}">${runningServices.length ? "桥接在线" : "桥接已停止"}</span>
            <span class="oauth-bridge-muted">${authenticatedServices.length} 个服务已拿到 OAuth 会话</span>
          </div>
          <div class="oauth-bridge-overview-actions">
            <button class="ghost-btn compact" data-action="oauthBridgeAdd">${icons.plus}<span>添加桥接服务</span></button>
          </div>
        </section>
        <section class="oauth-bridge-overview-card">
          <div class="oauth-bridge-overview-title">${icons.cloudSwap}<span>CC Switch</span></div>
          <div class="oauth-bridge-overview-main">${esc(currentSummary || "未检测到当前供应商")}</div>
          <div class="oauth-bridge-overview-meta">${activeApps.length} 个应用有供应商 · 本地代理端口 ${esc(ccSwitch.proxyPort || 15721)}${ccSwitch.running ? "，代理运行中" : "，代理未运行"}</div>
          <div class="oauth-bridge-overview-line">
            <span class="oauth-bridge-badge ${ccSwitch.running ? "success" : "neutral"}">${ccSwitch.running ? "代理在线" : "代理离线"}</span>
            <span class="oauth-bridge-muted">请求 ${Number(ccSwitch.totalRequests || 0)} 次，成功 ${Number(ccSwitch.successRequests || 0)} 次</span>
          </div>
          <div class="oauth-bridge-overview-actions">
            <button class="ghost-btn compact" data-action="oauthBridgeLoadLogs" data-service-id="__ccswitch__" data-stream="ccswitch">查看 CC Switch 日志</button>
            <button class="ghost-btn compact" data-action="oauthBridgeOpenCCSwitch">打开 CC Switch</button>
          </div>
        </section>
      </div>
    `;
  }

  function renderOAuthBridgeServiceCard(service, busy) {
    const models = service.models || [];
    const running = Boolean(service.running);
    const authenticated = Boolean(service.authenticated);
    const mappedApplications = service.mappedApplications || [];
    const mappedCurrent = mappedApplications.some((item) => item.isCurrent);
    const mappedKeyIssue = mappedApplications.some((item) => !item.keyHealthy);
    const logOpen = oauthBridgeLogTarget?.serviceId === service.id;
    const warning = (service.error && service.loaded) || service.oauthError || "";
    const modelItems = models.map((model) => `
      <span class="oauth-bridge-model-chip" title="${escAttr(model.model)}">
        <strong>${esc(model.displayName || model.model)}</strong>
        <span>${esc(model.model)}</span>
      </span>
    `).join("");
    return `
      <article class="oauth-bridge-card" data-service-id="${escAttr(service.id)}">
        <div class="oauth-bridge-card-head">
          <div class="oauth-bridge-card-title">
            <span class="oauth-bridge-status-dot ${running ? "online" : "offline"}" aria-hidden="true"></span>
            <div>
              <h3>${esc(service.name || "未命名桥接服务")}</h3>
              <p>${esc(service.host || "127.0.0.1")}:${esc(service.port || "")} · ${esc(service.url || "")}</p>
            </div>
          </div>
          <div class="oauth-bridge-badge-row">
            <span class="oauth-bridge-badge ${running ? "success" : "neutral"}">${running ? "运行中" : "已停止"}</span>
            <span class="oauth-bridge-badge ${authenticated ? "success" : "warning"}">${authenticated ? "OAuth 已授权" : "OAuth 未授权"}</span>
            ${mappedCurrent ? '<span class="oauth-bridge-badge accent">CC Switch 当前</span>' : ""}
            ${mappedKeyIssue ? '<span class="oauth-bridge-badge danger">本地密钥不一致</span>' : ""}
          </div>
        </div>
        ${warning ? `<div class="oauth-bridge-card-alert">${esc(warning)}</div>` : ""}
        <div class="oauth-bridge-metrics">
          <div><span>本地端口</span><strong>${esc(service.port || "—")}</strong></div>
          <div><span>进程状态</span><strong>${service.pid ? `PID ${esc(service.pid)}` : (running ? "运行中" : "未运行")}</strong></div>
          <div><span>OAuth 套餐</span><strong>${esc(service.oauthPlanType || (authenticated ? "已授权" : "未授权"))}</strong></div>
          <div><span>OAuth 到期</span><strong>${esc(service.oauthExpiresAt ? oauthBridgeTime(service.oauthExpiresAt) : "未获取")}</strong></div>
          <div><span>模型数量</span><strong>${models.length}</strong></div>
          <div><span>本地密钥</span><strong>${esc(service.apiKeyConfigured ? (service.apiKeyHint || "已配置") : "未配置")}</strong></div>
          <div><span>CC Switch 映射</span><strong>${mappedApplications.length} 个应用</strong></div>
          <div><span>健康状态</span><strong>${service.reachable ? "端口正常" : (service.error || "不可达")}</strong></div>
        </div>
        <section class="oauth-bridge-mapped-apps">
          <div class="oauth-bridge-mapped-head">
            <span class="oauth-bridge-mapped-title">CC Switch 应用</span>
            <span class="oauth-bridge-mapped-count">${mappedApplications.length ? `${mappedApplications.length} 个供应商映射` : "未添加映射"}</span>
          </div>
          ${mappedApplications.length ? `
            <div class="oauth-bridge-mapped-list">
              ${mappedApplications.map((mapping) => `
                <div class="oauth-bridge-mapped-row" data-mapping-app="${escAttr(mapping.appType)}" data-mapping-provider="${escAttr(mapping.providerId)}">
                  <div class="oauth-bridge-mapped-main">
                    <span class="oauth-bridge-mapped-app-label">${esc(mapping.appLabel || oauthBridgeAppTypeLabel(mapping.appType))}</span>
                    <span class="oauth-bridge-mapped-name">${esc(mapping.providerName || mapping.providerId)}</span>
                    <code class="oauth-bridge-mapped-id">${esc(mapping.providerId)}</code>
                  </div>
                  <div class="oauth-bridge-badge-row">
                    ${mapping.isCurrent ? '<span class="oauth-bridge-badge success">当前供应商</span>' : '<span class="oauth-bridge-badge subtle">未启用</span>'}
                    ${mapping.keyHealthy ? "" : '<span class="oauth-bridge-badge danger">密钥不一致</span>'}
                  </div>
                </div>
              `).join("")}
            </div>
          ` : '<div class="oauth-bridge-mapped-empty">桥接服务已独立运行；在下方 CC Switch 应用中添加供应商映射后，这里会显示所有引用它的应用。</div>'}
        </section>
        ${models.length ? `
          <details class="oauth-bridge-models">
            <summary>查看模型目录（${models.length}）</summary>
            <div class="oauth-bridge-model-list">${modelItems}</div>
          </details>
        ` : ""}
        <div class="oauth-bridge-card-actions">
          <button class="ghost-btn compact" data-action="${running ? "oauthBridgeStopService" : "oauthBridgeStartService"}" data-service-id="${escAttr(service.id)}" ${busy ? "disabled" : ""}>${running ? "停止" : "启动"}</button>
          ${running ? `<button class="ghost-btn compact" data-action="oauthBridgeRestartService" data-service-id="${escAttr(service.id)}" ${busy ? "disabled" : ""}>重启</button>` : ""}
          <button class="ghost-btn compact" data-action="oauthBridgeRefreshModels" data-service-id="${escAttr(service.id)}" ${busy || !running ? "disabled" : ""}>刷新模型</button>
          <button class="ghost-btn compact" data-action="oauthBridgeRefreshOAuth" data-service-id="${escAttr(service.id)}" ${busy || !running ? "disabled" : ""}>刷新 OAuth</button>
          <button class="ghost-btn compact ${logOpen ? "active" : ""}" data-action="oauthBridgeLoadLogs" data-service-id="${escAttr(service.id)}" data-stream="stdout">桥接日志</button>
          <button class="ghost-btn compact" data-action="oauthBridgeEdit" data-service-id="${escAttr(service.id)}">编辑</button>
          <button class="ghost-btn compact danger" data-action="oauthBridgeDelete" data-service-id="${escAttr(service.id)}" ${busy || mappedApplications.length ? "disabled" : ""} title="${mappedApplications.length ? "请先在 CC Switch 中移除引用该服务的供应商映射" : "删除桥接服务"}">删除</button>
        </div>
      </article>
    `;
  }

  function oauthBridgeSelectedApp(data) {
    const apps = data.apps || [];
    if (!apps.length) return null;
    return apps.find((app) => app.appType === oauthBridgeSelectedAppType)
      || apps.find((app) => app.appType === "codex" && (app.providers || []).length)
      || apps.find((app) => app.providers?.some((provider) => provider.isCurrent))
      || apps.find((app) => (app.providers || []).length)
      || apps[0];
  }

  function oauthBridgeMappingDefaultEditor(appType) {
    const data = state.oauthBridge || {};
    const services = data.services || [];
    const apps = data.apps || [];
    const service = services.find((item) => item.mappedApplications?.some((mapping) => mapping.appType === appType))
      || services[0]
      || null;
    if (!service) return null;
    const appProviders = (apps.find((app) => app.appType === appType)?.providers) || [];
    const usedIDs = new Set(appProviders.map((provider) => provider.id).filter(Boolean));
    let baseID = service.id;
    if (appType === "claude-desktop") baseID = `${service.id}-claude-desktop`;
    if (appType === "claude") baseID = `${service.id}-claude-code`;
    let providerID = baseID;
    let suffix = 2;
    while (usedIDs.has(providerID)) {
      providerID = `${baseID}-${suffix}`;
      suffix += 1;
    }
    return {
      appType,
      serviceId: service.id,
      providerName: service.name || "ChatGPT Plus OAuth",
      providerId: providerID,
    };
  }

  function renderOAuthBridgeMappingModal() {
    const editor = oauthBridgeMappingEditor;
    if (!editor) return "";
    const data = state.oauthBridge || {};
    const services = data.services || [];
    const apps = data.apps || [];
    const supported = apps.filter((app) => app.supportsBridgeMapping);
    const fallback = ["codex", "claude", "claude-desktop"].map((appType) => ({
      appType,
      appLabel: oauthBridgeAppTypeLabel(appType),
      supportsBridgeMapping: true,
    }));
    const choices = supported.length ? supported : fallback;
    return `
      <div class="modal-backdrop">
        <div class="modal-card oauth-bridge-mapping-modal" role="dialog" aria-modal="true" aria-label="添加 CC Switch 供应商映射">
          <div class="modal-header">
            <div class="modal-title">添加 CC Switch 供应商映射</div>
            <button class="icon-btn" data-action="oauthBridgeCloseMapping" title="关闭">${icons.x}</button>
          </div>
          <div class="modal-body oauth-bridge-editor-form">
            <div class="form-field">
              <label for="oauth-mapping-app-type">CC Switch 应用</label>
              <select id="oauth-mapping-app-type" class="field" data-oauth-mapping-field="appType">
                ${choices.map((app) => `<option value="${escAttr(app.appType)}" ${editor.appType === app.appType ? "selected" : ""}>${esc(app.appLabel || oauthBridgeAppTypeLabel(app.appType))}</option>`).join("")}
              </select>
              <span class="oauth-bridge-field-hint">一个桥接服务可以分别添加到多个 CC Switch 应用，各应用独立维护供应商。</span>
            </div>
            <div class="form-field">
              <label for="oauth-mapping-service">桥接服务</label>
              <select id="oauth-mapping-service" class="field" data-oauth-mapping-field="serviceId">
                ${services.map((service) => `<option value="${escAttr(service.id)}" ${editor.serviceId === service.id ? "selected" : ""}>${esc(service.name || service.id)} · ${esc(service.host || "127.0.0.1")}:${esc(service.port || "")}</option>`).join("")}
              </select>
            </div>
            <div class="oauth-bridge-form-grid">
              <div class="form-field">
                <label for="oauth-mapping-name">供应商名称</label>
                <input id="oauth-mapping-name" class="field" type="text" maxlength="160" value="${escAttr(editor.providerName || "")}" data-oauth-mapping-field="providerName" autocomplete="off" />
              </div>
              <div class="form-field">
                <label for="oauth-mapping-id">供应商 ID（可留空）</label>
                <input id="oauth-mapping-id" class="field" type="text" maxlength="160" value="${escAttr(editor.providerId || "")}" data-oauth-mapping-field="providerId" autocomplete="off" />
              </div>
            </div>
            <div class="oauth-bridge-inline-note">此操作只写入 CC Switch 供应商列表，并保持“未启用”；不会自动切换当前供应商，也不会把桥接服务绑定到单一应用。</div>
          </div>
          <div class="modal-footer">
            <button class="ghost-btn" data-action="oauthBridgeCloseMapping">取消</button>
            <button class="primary-btn" data-action="oauthBridgeSubmitMapping">添加映射</button>
          </div>
        </div>
      </div>
    `;
  }

  function renderOAuthBridgeProvidersSection(data, busy) {
    const ccSwitch = data.ccSwitch || {};
    const apps = data.apps || [];
    const selected = oauthBridgeSelectedApp(data);
    const providers = selected?.providers || [];
    return `
      <div class="oauth-bridge-section-head">
        <div>
          <h2>CC Switch 应用</h2>
          <p>与桥接服务独立管理。展示 CC Switch 已开启的全部应用及其供应商，切换后会自动刷新两侧状态。</p>
        </div>
        <span class="oauth-bridge-section-meta">本地代理端口 ${esc(ccSwitch.proxyPort || 15721)}</span>
      </div>
      ${ccSwitch.statusError && !ccSwitch.running ? `<div class="oauth-bridge-inline-note">${esc(ccSwitch.statusError)}</div>` : ""}
      ${apps.length ? `
        <div class="oauth-bridge-app-tabs" role="tablist" aria-label="CC Switch 应用">
          ${apps.map((app) => `
            <button class="oauth-bridge-app-tab ${selected?.appType === app.appType ? "active" : ""}" role="tab" aria-selected="${selected?.appType === app.appType}" data-action="oauthBridgeSelectApp" data-app-type="${escAttr(app.appType)}">
              <span class="oauth-bridge-app-dot ${app.currentProviderId ? "active" : ""}" aria-hidden="true"></span>
              <span>${esc(app.appLabel || oauthBridgeAppTypeLabel(app.appType))}</span>
              <span class="oauth-bridge-app-count">${(app.providers || []).length}</span>
            </button>
          `).join("")}
        </div>
        ${selected ? `
          <section class="oauth-bridge-app-panel" data-app-type="${escAttr(selected.appType)}">
            <div class="oauth-bridge-app-head">
              <div class="oauth-bridge-app-head-main">
                <h3>${esc(selected.appLabel || oauthBridgeAppTypeLabel(selected.appType))}</h3>
                <p>${selected.supportsCurrent
                  ? `当前供应商：${esc(selected.currentProviderName || "未设置")}`
                  : (selected.isAdditive ? "累加式应用：多个供应商可同时存在，不设唯一当前项" : "该应用由 CC Switch 专用流程管理")}</p>
              </div>
              <div class="oauth-bridge-app-actions">
                ${selected.supportsBridgeMapping
                  ? `<button class="ghost-btn compact" data-action="oauthBridgeOpenMapping" data-app-type="${escAttr(selected.appType)}" ${busy || !(data.services || []).length ? "disabled" : ""}>${icons.plus}<span>添加桥接供应商</span></button>`
                  : '<span class="oauth-bridge-badge subtle">CC Switch 原生管理</span>'}
              </div>
            </div>
            <div class="oauth-bridge-provider-list">
              ${providers.length ? providers.map((provider) => {
                const lockedOfficial = provider.category === "official" && !provider.hasAPIKey;
                const disabled = busy || lockedOfficial || !provider.switchable;
                const actionLabel = lockedOfficial
                  ? "请在 CC Switch 中切换"
                  : (!provider.switchable ? (selected.isAdditive ? "累加式" : "专用流程") : "切换");
                const title = provider.switchDisabledReason || (provider.isCurrent ? "当前正在使用" : `切换到 ${provider.name || provider.id}`);
                return `
                  <div class="oauth-bridge-provider-row ${provider.isCurrent ? "current" : ""}" data-provider-id="${escAttr(provider.id)}">
                    <div class="oauth-bridge-provider-main">
                      <div class="oauth-bridge-provider-name-row">
                        <strong>${esc(provider.name || provider.id)}</strong>
                        ${provider.isCurrent ? '<span class="oauth-bridge-badge success">当前供应商</span>' : ""}
                        ${provider.linkedServiceId ? `<span class="oauth-bridge-badge subtle" title="${escAttr(provider.linkedServiceName || "")}">桥接服务 · ${esc(provider.linkedServiceName || provider.linkedServiceId)}</span>` : ""}
                        ${provider.linkedServiceId && !provider.keyHealthy ? '<span class="oauth-bridge-badge danger">本地密钥不一致</span>' : ""}
                      </div>
                      <div class="oauth-bridge-provider-meta">
                        <span>${esc(provider.id)}</span>
                        <span>${esc(provider.baseURL || "官方默认地址")}</span>
                        <span>模型 ${esc(provider.model || "默认")}</span>
                      </div>
                    </div>
                    <div class="oauth-bridge-provider-action">
                      ${provider.isCurrent
                        ? '<span class="oauth-bridge-current-label">使用中</span>'
                        : `<button class="ghost-btn compact" data-action="oauthBridgeSwitchProvider" data-app-type="${escAttr(selected.appType)}" data-provider-id="${escAttr(provider.id)}" data-force="false" ${disabled ? "disabled" : ""} title="${escAttr(title)}">${esc(actionLabel)}</button>`}
                    </div>
                  </div>
                `;
              }).join("") : `<div class="oauth-bridge-empty-inline">${selected.supportsBridgeMapping ? "该应用还没有供应商，可点击右上角添加桥接供应商。" : "该应用还没有供应商，请在 CC Switch 中添加。"}</div>`}
            </div>
          </section>
        ` : ""}
      ` : '<div class="oauth-bridge-empty-inline">未读取到 CC Switch 应用</div>'}
    `;
  }

  function renderOAuthBridgeLogPanel() {
    if (!oauthBridgeLogTarget) return "";
    const target = oauthBridgeLogTarget;
    const data = state.oauthBridge || {};
    const log = data.log;
    const matching = log && log.serviceId === target.serviceId && log.stream === target.stream;
    const service = (data.services || []).find((item) => item.id === target.serviceId);
    const isCCSwitch = target.serviceId === "__ccswitch__" || target.stream === "ccswitch";
    const title = isCCSwitch ? "CC Switch 日志" : `${service?.name || target.serviceId || "桥接服务"} 日志`;
    const streamTabs = isCCSwitch ? "" : `
      <button class="oauth-bridge-log-tab ${target.stream === "stdout" ? "active" : ""}" data-action="oauthBridgeLoadLogs" data-service-id="${escAttr(target.serviceId)}" data-stream="stdout">stdout</button>
      <button class="oauth-bridge-log-tab ${target.stream === "stderr" ? "active" : ""}" data-action="oauthBridgeLoadLogs" data-service-id="${escAttr(target.serviceId)}" data-stream="stderr">stderr</button>
    `;
    const text = matching
      ? (log.text || (log.error ? "" : "（暂无日志）"))
      : "正在加载日志…";
    return `
      <section class="oauth-bridge-log-card" id="oauth-bridge-log-panel">
        <div class="oauth-bridge-log-head">
          <div class="oauth-bridge-log-title">${icons.file}<span>${esc(title)}</span></div>
          <div class="oauth-bridge-log-actions">
            ${streamTabs}
            <button class="ghost-btn compact" data-action="oauthBridgeLoadLogs" data-service-id="${escAttr(target.serviceId)}" data-stream="${escAttr(target.stream)}">${icons.refresh}<span>刷新</span></button>
            <button class="ghost-btn compact" data-action="oauthBridgeCopyLog">${icons.copy}<span>复制</span></button>
            <button class="ghost-btn compact" data-action="oauthBridgeCloseLog">${icons.x}<span>关闭</span></button>
          </div>
        </div>
        ${matching?.error ? `<div class="oauth-bridge-log-error">${esc(log.error)}</div>` : ""}
        <pre class="oauth-bridge-log-text">${esc(text)}</pre>
      </section>
    `;
  }

  function renderOAuthBridgeSkeleton() {
    return `
      <div class="oauth-bridge-overview-grid" aria-label="正在读取桥接状态">
        ${Array.from({ length: 3 }, () => `
          <div class="oauth-bridge-overview-card oauth-bridge-skeleton-card">
            ${skeletonLine("42%", 13)}
            ${skeletonLine("66%", 20)}
            ${skeletonLine("78%", 12)}
            ${skeletonLine("54%", 12)}
          </div>
        `).join("")}
      </div>
      <div class="oauth-bridge-section-head">
        ${skeletonLine("18%", 16)}
      </div>
      ${Array.from({ length: 2 }, () => `
        <div class="oauth-bridge-card oauth-bridge-skeleton-card">
          <div class="oauth-bridge-card-head">
            <div class="oauth-bridge-card-title">
              <span class="skeleton" style="width:12px;height:12px;border-radius:50%"></span>
              <div>${skeletonLine("180px", 14)}${skeletonLine("260px", 11)}</div>
            </div>
            ${skeletonLine("140px", 20)}
          </div>
          <div class="oauth-bridge-metrics">
            ${Array.from({ length: 4 }, () => `<div>${skeletonLine("44%", 11)}${skeletonLine("64%", 16)}</div>`).join("")}
          </div>
        </div>
      `).join("")}
    `;
  }

  function renderOAuthBridgePage() {
    const data = state.oauthBridge || emptyState().oauthBridge;
    const services = data.services || [];
    const busy = Boolean(data.operation);
    const showSkeleton = (!data.loaded && !services.length) || (data.refreshing && !services.length);
    return `
      <section class="native-route-page oauth-bridge-page">
        <header class="native-route-header">
          <div class="native-route-heading">
            <span class="native-route-icon">${icons.oauthBridge}</span>
            <div><h1>OAuth 桥接</h1><p>独立管理本机 OAuth 桥接服务，以及 CC Switch 各应用的供应商状态</p></div>
          </div>
          <div class="native-route-header-actions">
            <button class="ghost-btn compact" data-action="oauthBridgeOpenCCSwitch">打开 CC Switch</button>
            <button class="ghost-btn compact" data-action="oauthBridgeRefresh" ${data.refreshing ? "disabled" : ""}>${icons.refresh}<span>${data.refreshing ? "刷新中" : "刷新状态"}</span></button>
            <button class="primary-btn compact" data-action="oauthBridgeAdd">${icons.plus}<span>添加桥接服务</span></button>
          </div>
        </header>
        <div class="native-route-content oauth-bridge-content">
          ${data.operation ? `<div class="oauth-bridge-operation" role="status"><span class="oauth-bridge-spinner" aria-hidden="true"></span>${esc(data.operation)}</div>` : ""}
          ${data.error ? `<div class="oauth-bridge-error" role="alert">${icons.alert}<span>${esc(data.error)}</span></div>` : ""}
          ${showSkeleton ? renderOAuthBridgeSkeleton() : `
            ${renderOAuthBridgeOverview(data)}
            ${renderOAuthBridgeLogPanel()}
            <div class="oauth-bridge-section-head">
              <div>
                <h2>桥接服务</h2>
                <p>每个服务独立运行在本地回环端口，并通过 ChatGPT Plus OAuth 访问上游模型。</p>
              </div>
              <span class="oauth-bridge-section-meta">${services.length} 个服务</span>
            </div>
            ${services.length ? services.map((service) => renderOAuthBridgeServiceCard(service, busy)).join("") : `
              <div class="oauth-bridge-empty">
                <span class="oauth-bridge-empty-icon">${icons.oauthBridge}</span>
                <h3>还没有桥接服务</h3>
                <p>添加一个本地 OAuth 桥接服务后，可在下方任意受支持的 CC Switch 应用中按需添加供应商映射。</p>
                <button class="primary-btn compact" data-action="oauthBridgeAdd">${icons.plus}<span>添加桥接服务</span></button>
              </div>
            `}
            ${renderOAuthBridgeProvidersSection(data, busy)}
          `}
        </div>
      </section>
    `;
  }

  function renderOAuthBridgeEditorModal() {
    const editor = oauthBridgeEditor;
    if (!editor) return "";
    const isEdit = editor.mode === "edit";
    const title = isEdit ? "编辑桥接服务" : "添加桥接服务";
    return `
      <div class="modal-backdrop">
        <div class="modal-card oauth-bridge-editor-modal" role="dialog" aria-modal="true" aria-label="${escAttr(title)}">
          <div class="modal-header">
            <div class="modal-title">${esc(title)}</div>
            <button class="icon-btn" data-action="oauthBridgeCloseEditor" title="关闭">${icons.x}</button>
          </div>
          <form class="modal-body oauth-bridge-editor-form" data-oauth-bridge-form="1">
            <div class="oauth-bridge-form-grid">
              <div class="form-field">
                <label for="oauth-bridge-field-name">服务名称</label>
                <input id="oauth-bridge-field-name" class="field" type="text" maxlength="160" value="${escAttr(editor.name || "")}" data-oauth-field="name" autocomplete="off" />
              </div>
              <div class="form-field">
                <label for="oauth-bridge-field-port">本地端口</label>
                <input id="oauth-bridge-field-port" class="field" type="number" min="1024" max="65535" value="${escAttr(editor.port || "")}" data-oauth-field="port" autocomplete="off" />
              </div>
            </div>
            <div class="oauth-bridge-form-grid">
              <div class="form-field">
                <label for="oauth-bridge-field-host">监听地址</label>
                <input id="oauth-bridge-field-host" class="field" type="text" value="${escAttr(editor.host || "127.0.0.1")}" data-oauth-field="host" autocomplete="off" />
                <span class="oauth-bridge-field-hint">仅允许本机回环地址：127.0.0.1 或 localhost</span>
              </div>
              <div class="form-field">
                <label for="oauth-bridge-field-defaultModel">默认模型</label>
                <input id="oauth-bridge-field-defaultModel" class="field" type="text" value="${escAttr(editor.defaultModel || "gpt-6.3-astra")}" data-oauth-field="defaultModel" autocomplete="off" />
              </div>
            </div>
            <div class="form-field">
              <div class="oauth-bridge-field-head">
                <label for="oauth-bridge-field-apiKey">本地 API 密钥</label>
                <button type="button" class="ghost-btn tiny" data-action="oauthBridgeGenerateKey">生成新密钥</button>
              </div>
              <input id="oauth-bridge-field-apiKey" class="field" type="password" value="${escAttr(editor.apiKey || "")}" data-oauth-field="apiKey" placeholder="${isEdit ? escAttr(`当前已配置 ${editor.apiKeyHint || ""}，留空保持不变`) : "输入或生成一个本地密钥"}" autocomplete="new-password" />
              <span class="oauth-bridge-field-hint">密钥仅在本机服务之间使用，不会写入模型请求日志；编辑时留空保持当前密钥。</span>
            </div>
            <label class="oauth-bridge-check">
              <input type="checkbox" data-oauth-field="autoStart" ${editor.autoStart ? "checked" : ""} />
              <span>登录后自动启动桥接服务</span>
            </label>
            <details class="oauth-bridge-advanced">
              <summary>高级配置</summary>
              <div class="oauth-bridge-advanced-body">
                <div class="form-field">
                  <label for="oauth-bridge-field-nodePath">Node 可执行文件</label>
                  <input id="oauth-bridge-field-nodePath" class="field" type="text" value="${escAttr(editor.nodePath || "")}" data-oauth-field="nodePath" autocomplete="off" />
                </div>
                <div class="form-field">
                  <label for="oauth-bridge-field-scriptPath">bridge.mjs 路径</label>
                  <input id="oauth-bridge-field-scriptPath" class="field" type="text" value="${escAttr(editor.scriptPath || "")}" data-oauth-field="scriptPath" autocomplete="off" />
                </div>
                <div class="form-field">
                  <label for="oauth-bridge-field-upstreamBaseUrl">上游 API 地址</label>
                  <input id="oauth-bridge-field-upstreamBaseUrl" class="field" type="text" value="${escAttr(editor.upstreamBaseUrl || "https://api.openai.com/v1")}" data-oauth-field="upstreamBaseUrl" autocomplete="off" />
                </div>
                ${isEdit ? `
                  <div class="oauth-bridge-readonly-grid">
                    <div><span>服务 ID</span><code>${esc(editor.serviceId || "")}</code></div>
                    <div><span>LaunchAgent</span><code>${esc(editor.launchAgentLabel || "")}</code></div>
                    <div><span>stdout 日志</span><code title="${escAttr(editor.stdoutPath || "")}">${esc(editor.stdoutPath || "")}</code></div>
                    <div><span>stderr 日志</span><code title="${escAttr(editor.stderrPath || "")}">${esc(editor.stderrPath || "")}</code></div>
                  </div>
                ` : ""}
              </div>
            </details>
          </form>
          <div class="modal-footer">
            <button class="ghost-btn" data-action="oauthBridgeCloseEditor">取消</button>
            <button class="primary-btn" data-action="oauthBridgeSubmitEditor">${isEdit ? "保存" : "添加并启动"}</button>
          </div>
        </div>
      </div>
    `;
  }

  function syncOAuthBridgeEditorFromForm() {
    if (!oauthBridgeEditor) return;
    document.querySelectorAll("[data-oauth-field]").forEach((element) => {
      const field = element.dataset.oauthField;
      if (!field) return;
      oauthBridgeEditor[field] = element.type === "checkbox" ? element.checked : element.value;
    });
  }

  function submitOAuthBridgeEditor() {
    if (!oauthBridgeEditor) return;
    syncOAuthBridgeEditorFromForm();
    const editor = oauthBridgeEditor;
    const name = String(editor.name || "").trim();
    const host = String(editor.host || "127.0.0.1").trim().toLowerCase();
    const port = Number(editor.port);
    const nodePath = String(editor.nodePath || "").trim();
    const scriptPath = String(editor.scriptPath || "").trim();
    if (!name) { toast("请输入服务名称", "error"); return; }
    if (!["127.0.0.1", "localhost"].includes(host)) {
      toast("监听地址仅支持 127.0.0.1 或 localhost", "error");
      return;
    }
    if (!Number.isInteger(port) || port < 1024 || port > 65535) {
      toast("端口必须在 1024 到 65535 之间", "error");
      return;
    }
    if (!nodePath || !scriptPath) {
      toast("请填写有效的 Node 路径和 bridge.mjs 路径", "error");
      return;
    }
    const apiKey = String(editor.apiKey || "").trim();
    if (editor.mode === "add" && !apiKey) {
      toast("请填写或生成本地 API 密钥", "error");
      return;
    }
    document.querySelectorAll('[data-action="oauthBridgeSubmitEditor"]').forEach((button) => { button.disabled = true; });
    send("oauthBridgeSaveService", {
      serviceId: editor.mode === "edit" ? (editor.serviceId || "") : "",
      name,
      host,
      port,
      apiKey,
      nodePath,
      scriptPath,
      autoStart: Boolean(editor.autoStart),
      defaultModel: String(editor.defaultModel || "").trim(),
      upstreamBaseUrl: String(editor.upstreamBaseUrl || "").trim(),
    });
  }

  function syncOAuthBridgeMappingEditorFromForm() {
    if (!oauthBridgeMappingEditor) return;
    document.querySelectorAll("[data-oauth-mapping-field]").forEach((element) => {
      const field = element.dataset.oauthMappingField;
      if (field) oauthBridgeMappingEditor[field] = element.value;
    });
  }

  function submitOAuthBridgeMapping() {
    if (!oauthBridgeMappingEditor) return;
    syncOAuthBridgeMappingEditorFromForm();
    const editor = oauthBridgeMappingEditor;
    const appType = String(editor.appType || "").trim();
    const serviceId = String(editor.serviceId || "").trim();
    const providerName = String(editor.providerName || "").trim();
    const providerId = String(editor.providerId || "").trim();
    if (!appType) { toast("请选择 CC Switch 应用", "error"); return; }
    if (!serviceId) { toast("请选择桥接服务", "error"); return; }
    if (!providerName) { toast("请输入供应商名称", "error"); return; }
    document.querySelectorAll('[data-action="oauthBridgeSubmitMapping"]').forEach((button) => { button.disabled = true; });
    send("oauthBridgeAddMapping", { appType, serviceId, providerName, providerId });
  }

  function renderNativeRoutePage() {
    if (nativeRoute === "openDot") return renderNativeDotPage();
    if (nativeRoute === "openLibrary") return renderNativeLibraryPage();
    if (nativeRoute === "webScheduled") return renderNativeScheduledPage();
    if (nativeRoute === "webPlugins") return renderNativePluginsPage();
    if (nativeRoute === "oauthBridge") return renderOAuthBridgePage();
    return "";
  }

  function renderBootSkeleton() {
    $("#app")?.classList.toggle("sidebar-collapsed", sidebarCollapsed);
    const banners = $("#banners");
    if (banners) banners.innerHTML = "";
    renderSidebarSkeleton();
    const main = $("#main-content");
    if (main) main.innerHTML = renderConversationSkeleton();
    const voice = $("#voice-root");
    if (voice) voice.innerHTML = "";
    const modal = $("#modal-root");
    if (modal) modal.innerHTML = "";
    const popover = $("#popover-root");
    if (popover) popover.innerHTML = "";
  }

  function renderMain() {
    const root = $("#main-content");
    if (!state.auth.isAuthenticated) {
      morphHTML(root, renderSignIn());
      return;
    }
    if (nativeRoute && localNativeRoutes.has(nativeRoute)) {
      morphHTML(root, renderNativeRoutePage());
      return;
    }
    if (state.connection.isConnecting &&
        !(state.projects || []).length &&
        !(state.threads || []).length) {
      morphHTML(root, renderHomeSkeleton());
      return;
    }
    if (state.selectedThread) {
      morphHTML(root, renderConversation());
      const targetScrollTop = restoreScrollTop;
      const shouldFollowBottom = followBottomOnRender;
      const targetThreadID = state.selectedThreadID;
      const renderToken = ++messageScrollRenderToken;
      requestAnimationFrame(() => {
        if (renderToken !== messageScrollRenderToken) return;
        const scroller = document.querySelector(".messages-scroll");
        if (!scroller) return;
        const userMovedSinceRender = messageScrollUserRevision !== messageScrollUserRevisionOnRender;
        if (shouldFollowBottom && !(userMovedSinceRender && !messageScrollPinnedToBottom)) {
          scroller.scrollTop = scroller.scrollHeight;
          messageScrollPinnedToBottom = true;
        } else if (userMovedSinceRender && !messageScrollPinnedToBottom) {
          scroller.scrollTop = messageScrollTop;
        } else if (targetScrollTop !== null) {
          scroller.scrollTop = targetScrollTop;
        }
        scroller.dataset.scrollReady = "1";
        messageScrollThreadID = targetThreadID;
      });
    } else {
      morphHTML(root, renderHome());
    }
    lastRenderedThreadID = state.selectedThreadID;
  }

  function renderSignIn() {
    const signingIn = state.auth.isSigningIn;
    return `
      <section class="signin-view">
        <div class="signin-card">
          <div class="signin-hero">
            <div class="brand-mark">${icons.brandLarge}</div>
            <h1>使用 ChatGPT 账号登录</h1>
            <p>使用已购买 ChatGPT Plus 的 ChatGPT 账号登录。凭据只保存在本机 macOS 钥匙串中；登录后通过官方 OAuth 授权，把 ChatGPT 套餐额度用于本地项目和会话。</p>
          </div>
          <div class="signin-features">
            <div class="signin-feature">${icons.check}<span>使用官方 Sign in with ChatGPT（PKCE + loopback 回调）</span></div>
            <div class="signin-feature">${icons.folder}<span>不依赖 ~/.codex，使用独立 CODEX_HOME</span></div>
            <div class="signin-feature">${icons.cloud}<span>模型列表来自已授权 ChatGPT 账号</span></div>
            <div class="signin-feature">${icons.alert}<span>账号安全策略要求的验证仍在官方授权页完成</span></div>
          </div>
          <div class="signin-actions">
            <button class="primary-btn" data-action="signIn" ${signingIn ? "disabled" : ""}>
              ${signingIn ? '<span class="spinner"></span>' : icons.chat}
              <span>${signingIn ? "等待浏览器完成授权..." : "使用 ChatGPT 登录"}</span>
            </button>
            ${signingIn ? '<button class="text-link" data-action="cancelSignIn">取消登录</button>' : ""}
            <div class="text-link">${esc(state.auth.statusText)}</div>
          </div>
        </div>
      </section>
    `;
  }

  function renderLegacyHome() {
    return `
      <section class="home-view">
        <div class="home-hero">
          <div class="hero-mark">${icons.hero}</div>
          <div class="hero-title">我们要构建什么？</div>
        </div>
        <div class="composer-area">${renderComposer(false)}</div>
      </section>
    `;
  }

  function formatDuration(milliseconds) {
    const value = Number(milliseconds || 0);
    if (!Number.isFinite(value) || value <= 0) return "";
    if (value < 1000) return `${Math.round(value)} ms`;
    return `${(value / 1000).toFixed(value >= 10000 ? 0 : 1)} s`;
  }

  function formatCodexDuration(milliseconds) {
    const rawMilliseconds = Math.max(0, Number(milliseconds || 0));
    if (rawMilliseconds > 0 && rawMilliseconds < 1000) return "<1秒";
    const totalSeconds = Math.floor(rawMilliseconds / 1000);
    if (totalSeconds < 1) return "0秒";
    const days = Math.floor(totalSeconds / 86400);
    const hours = Math.floor((totalSeconds % 86400) / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    if (days > 0) return `${days}天${hours}小时${minutes}分钟`;
    if (hours > 0) return `${hours}小时${minutes}分钟${seconds}秒`;
    if (minutes > 0) return `${minutes}分钟${seconds}秒`;
    return `${seconds}秒`;
  }

  function formatClockTime(timestampMs) {
    const value = Number(timestampMs || 0);
    if (!Number.isFinite(value) || value <= 0) return "";
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return "";
    return `${String(date.getHours()).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;
  }

  function transcriptItemTimestamp(item, fallback = 0) {
    const candidates = [
      item?._turnCompletedAtMs,
      item?.completedAtMs,
      item?._turnStartedAtMs,
      item?.startedAtMs,
      fallback,
    ];
    for (const value of candidates) {
      const number = Number(value || 0);
      if (Number.isFinite(number) && number > 0) return number;
    }
    return 0;
  }

  function transcriptTurnId(item, fallbackIndex = 0) {
    return String(item?._turnId || item?.turnId || `turn-${fallbackIndex}`);
  }

  function isCodexWorkItem(item) {
    if (!item?.type) return false;
    if (item.type === "userMessage" || item.type === "steeringUserMessage") return false;
    if (item.type === "notice") return false;
    if (item.type === "agentMessage") return item.phase === "commentary";
    return true;
  }

  function transcriptJSON(value) {
    if (value === undefined || value === null) return "";
    try {
      return JSON.stringify(value, null, 2);
    } catch (_) {
      return String(value);
    }
  }

  function transcriptStatus(item) {
    if (item?._streaming) return "inProgress";
    if (typeof item?.status === "string" && item.status) return item.status;
    if (item?._turnStatus === "failed") return "failed";
    if (item?._turnStatus === "interrupted") return "declined";
    if (item?._lifecycle === "completed") return "completed";
    return "pending";
  }

  function activityMarker(status) {
    if (status === "inProgress" || status === "in_progress" || status === "running") {
      return '<span class="activity-marker running"><span class="spinner mini-spinner"></span></span>';
    }
    if (status === "failed" || status === "declined") {
      return '<span class="activity-marker failed">✕</span>';
    }
    return '<span class="activity-marker completed">✓</span>';
  }

  function renderExpandableActivityText(text, options = {}) {
    const normalized = String(text ?? "").replace(/\r\n?/g, "\n").replace(/\n+$/, "");
    if (!normalized) return "";
    const lines = normalized.split("\n");
    const previewLines = Math.max(1, Number(options.previewLines || 3));
    const preview = lines.slice(0, previewLines).join("\n");
    const truncated = lines.length > previewLines;
    const open = Boolean(transcriptDetailsExpanded || options.open);
    const renderText = options.diff ? renderDiffText : esc;
    const previewHtml = `<pre class="activity-pre activity-pre-preview ${options.diff ? "diff-pre" : ""}">${renderText(preview)}${truncated ? "\n…" : ""}</pre>`;
    if (!truncated) return previewHtml;
    return `${previewHtml}
      <details class="activity-details" ${open ? "open" : ""}>
        <summary>${esc(options.summary || `展开完整内容（${lines.length} 行）`)}</summary>
        <pre class="activity-pre ${options.diff ? "diff-pre" : ""}">${renderText(normalized)}</pre>
      </details>`;
  }

  function renderActivityShell(item, options) {
    const status = options.status || transcriptStatus(item);
    const running = status === "inProgress" || status === "in_progress";
    const failed = status === "failed" || status === "declined";
    const expanded = Boolean(options.open ?? (running || failed));
    const statusLabel = running ? "进行中" : (status === "failed" ? "失败" : (status === "declined" ? "已停止" : ""));
    return `
      <div class="transcript-cell activity-cell activity-${escAttr(options.kind || "activity")} status-${escAttr(status)}">
        <details class="codex-activity-disclosure" ${expanded ? "open" : ""}>
          <summary class="activity-summary codex-activity-summary">
            ${activityMarker(status)}
            <span class="activity-title codex-activity-title">${options.title || ""}</span>
            ${options.subtitle ? `<span class="activity-subtitle">${options.subtitle}</span>` : ""}
            ${statusLabel ? `<span class="activity-status codex-activity-status">${statusLabel}</span>` : ""}
            <span class="activity-chevron">›</span>
          </summary>
          ${options.body ? `<div class="activity-body codex-activity-body">${options.body}</div>` : ""}
        </details>
      </div>
    `;
  }

  function renderLegacyUserAttachments(blocks) {
    if (!blocks.length) return "";
    const root = state.selectedThread?.cwd || "";
    const images = [];
    const chips = [];
    for (const block of blocks) {
      const type = String(block?.type || "file");
      if (type === "localImage" || type === "image") {
        const rawPath = String(block?.path || "");
        const remote = type === "image" ? String(block?.url || "") : "";
        const absolute = rawPath ? resolveLocalPreviewPath(rawPath, root) : "";
        const source = absolute ? localPreviewSchemeURL(absolute) : remote;
        if (source) {
          images.push(`
            <button class="user-image-thumb" data-action="openPreview" data-path="${escAttr(absolute || rawPath)}" data-root="${escAttr(root)}" title="打开图片预览">
              <img src="${escAttr(source)}" alt="${escAttr(rawPath.split("/").pop() || "图片")}" loading="lazy" />
            </button>
          `);
        } else {
          chips.push(`<span class="message-attachment-chip">图片${rawPath ? ` · ${esc(rawPath.split("/").pop())}` : ""}</span>`);
        }
      } else {
        const label = type === "localAudio" || type === "audio"
          ? `音频${block?.path ? ` · ${String(block.path).split("/").pop()}` : ""}`
          : (type === "skill" ? `技能 · ${block?.name || "skill"}` : `@${block?.name || type}`);
        chips.push(`<span class="message-attachment-chip">${esc(label)}</span>`);
      }
    }
    return `
      ${images.length ? `<div class="user-image-grid">${images.join("")}</div>` : ""}
      ${chips.length ? `<div class="message-attachments">${chips.join("")}</div>` : ""}
    `;
  }

  function renderCodexMessageActions(text, timestampMs, kind = "assistant") {
    const copyId = registerCopyText(text || "");
    const time = formatClockTime(timestampMs);
    const copy = `<button class="codex-message-action" data-action="copyText" data-copy-id="${escAttr(copyId)}" title="复制">${icons.copy}</button>`;
    if (kind === "user") {
      return `
        <div class="codex-message-actions codex-user-message-actions">
          ${time ? `<span class="codex-message-time">${esc(time)}</span>` : ""}
          ${copy}
        </div>
      `;
    }
    return `
      <div class="codex-message-actions">
        ${copy}
        <button class="codex-message-action" data-action="openMessageMenu" data-copy-id="${escAttr(copyId)}" title="更多操作">···</button>
        ${time ? `<span class="codex-message-time">${esc(time)}</span>` : ""}
      </div>
    `;
  }

  function renderLegacyUserTranscriptItem(item) {
    const content = Array.isArray(item?.content) ? item.content : [];
    const text = content
      .filter((block) => block?.type === "text")
      .map((block) => String(block.text || ""))
      .join("\n")
      .trim();
    const attachments = content.filter((block) => block?.type !== "text");
    const attachmentHtml = renderUserAttachments(attachments);
    const timestamp = transcriptItemTimestamp(item);
    return `
      <div class="message-row user transcript-message transcript-user">
        <div class="codex-user-stack">
          ${attachmentHtml}
          <div class="message-bubble">
            ${item?._optimistic ? '<div class="message-pending">发送中...</div>' : ""}
            ${text ? `<div class="markdown-body">${renderMarkdown(text, { visualizations: false })}</div>` : ""}
          </div>
          ${renderCodexMessageActions(text, timestamp, "user")}
        </div>
      </div>
    `;
  }

  function renderLegacyAgentTranscriptItem(item) {
    const text = String(item?.text || "");
    const streaming = Boolean(item?._streaming);
    if (!text && !streaming) return "";
    const timestamp = transcriptItemTimestamp(item);
    const isCommentary = item?.phase === "commentary";
    return `
      <div class="message-row assistant transcript-message transcript-agent ${isCommentary ? "commentary" : "final-answer"}">
        <div class="message-bubble">
          ${text
            ? `<div class="markdown-body">${renderMarkdown(text, { visualizations: true })}</div>`
            : '<div class="agent-stream-placeholder"><span class="spinner mini-spinner"></span><span>正在生成...</span></div>'}
          ${!isCommentary && text ? renderCodexMessageActions(text, timestamp, "assistant") : ""}
        </div>
      </div>
    `;
  }

  function renderReasoningTranscriptItem(item) {
    const summary = Array.isArray(item?.summary) ? item.summary.filter(Boolean) : [];
    const content = Array.isArray(item?.content) ? item.content.filter(Boolean) : [];
    const streaming = Boolean(item?._streaming);
    const primary = summary.length ? summary.join("\n\n") : content.join("\n\n");
    if (!primary && !streaming) return "";
    const body = `
      ${summary.length ? `<div class="reasoning-section">${renderMarkdown(summary.join("\n\n"), { visualizations: false })}</div>` : ""}
      ${content.length && content.join("\n\n") !== summary.join("\n\n") ? `
        <div class="reasoning-section-label">原始推理</div>
        <div class="reasoning-section">${renderMarkdown(content.join("\n\n"), { visualizations: false })}</div>
      ` : ""}
      ${!primary ? '<div class="activity-running">正在分析问题...</div>' : ""}
    `;
    return renderActivityShell(item, {
      kind: "reasoning",
      status: streaming ? "inProgress" : "completed",
      title: streaming ? "正在思考" : "已思考",
      open: streaming || transcriptDetailsExpanded,
      body,
    });
  }

  function renderPlanTranscriptItem(item) {
    const text = String(item?.text || "");
    const streaming = Boolean(item?._streaming);
    if (!text && !streaming) return "";
    return `
      <div class="transcript-cell plan-cell">
        <div class="plan-cell-head">
          ${activityMarker(streaming ? "inProgress" : "completed")}
          <span class="plan-cell-title">${streaming ? "正在生成计划" : "提议计划"}</span>
        </div>
        <div class="plan-cell-body markdown-body">
          ${text ? renderMarkdown(text, { visualizations: false }) : '<div class="activity-running">正在整理步骤...</div>'}
        </div>
      </div>
    `;
  }

  function renderTurnPlanTranscriptItem(item) {
    const plan = Array.isArray(item?.plan) ? item.plan : [];
    const completed = plan.filter((step) => step?.status === "completed").length;
    const streaming = Boolean(item?._streaming);
    const explanation = String(item?.explanation || "").trim();
    const stepsHtml = plan.length ? plan.map((step) => {
      const status = String(step?.status || "pending");
      const stepText = String(step?.step || "");
      return `
        <li class="plan-step status-${escAttr(status)}">
          <span class="plan-step-marker">${status === "completed" ? "✔" : "□"}</span>
          <span class="plan-step-text">${esc(stepText)}</span>
          <span class="plan-step-status">${esc(taskStatusLabel(status))}</span>
        </li>
      `;
    }).join("") : '<li class="plan-step empty">未提供步骤</li>';
    return `
      <div class="transcript-cell plan-cell turn-plan-cell">
        <div class="plan-cell-head">
          ${activityMarker(streaming ? "inProgress" : "completed")}
          <span class="plan-cell-title">已更新计划</span>
          <span class="plan-progress-count">${completed}/${plan.length} 已完成</span>
        </div>
        ${explanation ? `<div class="plan-explanation">${renderMarkdown(explanation, { visualizations: false })}</div>` : ""}
        <ul class="plan-step-list">${stepsHtml}</ul>
      </div>
    `;
  }

  function renderCommandTranscriptItem(item) {
    const status = transcriptStatus(item);
    const command = String(item?.command || "");
    const firstLine = command.split("\n").find((line) => line.trim()) || command;
    const cwd = String(item?.cwd || "");
    const output = String(item?.aggregatedOutput || item?._output || "");
    const exitCode = item?.exitCode;
    const duration = formatDuration(item?.durationMs);
    const stdin = String(item?._stdin || "");
    const meta = [];
    if (cwd) meta.push(`<span class="activity-meta-item" title="${escAttr(cwd)}">${icons.folder}<span>${esc(cwd.split("/").filter(Boolean).pop() || cwd)}</span></span>`);
    if (exitCode !== undefined && exitCode !== null) meta.push(`<span class="activity-meta-item">退出码 ${esc(exitCode)}</span>`);
    if (duration) meta.push(`<span class="activity-meta-item">${esc(duration)}</span>`);
    const body = `
      <pre class="command-line"><span class="command-prompt">$</span> ${esc(command)}</pre>
      ${meta.length ? `<div class="activity-meta-row">${meta.join("")}</div>` : ""}
      ${stdin ? `<div class="terminal-stdin"><div class="activity-section-label">终端输入</div><pre class="activity-pre">${esc(stdin)}</pre></div>` : ""}
      ${output ? renderExpandableActivityText(output, { open: status === "failed" }) : (status === "inProgress" ? '<div class="activity-running">正在等待命令输出...</div>' : "")}
    `;
    const commandLabel = firstLine ? `<code>${esc(firstLine.slice(0, 160))}</code>` : "";
    const title = status === "inProgress" || status === "in_progress"
      ? `正在运行命令${commandLabel ? ` ${commandLabel}` : ""}`
      : (status === "failed"
        ? `命令失败${commandLabel ? ` ${commandLabel}` : ""}`
        : (status === "declined"
          ? `已停止命令${commandLabel ? ` ${commandLabel}` : ""}`
          : `已运行命令${commandLabel ? ` ${commandLabel}` : ""}`));
    return renderActivityShell(item, {
      kind: "command",
      status,
      title,
      body,
    });
  }

  function patchKindInfo(kind) {
    if (typeof kind === "string") {
      return { type: kind, label: kind === "add" ? "新增" : (kind === "delete" ? "删除" : "修改"), movePath: "" };
    }
    const type = String(kind?.type || "update");
    return {
      type,
      label: type === "add" ? "新增" : (type === "delete" ? "删除" : "修改"),
      movePath: String(kind?.movePath || ""),
    };
  }

  function renderFileChangeTranscriptItem(item) {
    const status = transcriptStatus(item);
    const changes = Array.isArray(item?.changes) ? item.changes : [];
    const title = status === "inProgress" || status === "in_progress"
      ? (changes.length ? `正在编辑 ${changes.length} 个文件` : "正在准备编辑文件")
      : (changes.length ? `编辑了 ${changes.length} 个文件` : "已编辑文件");
    const fileSummary = changes.length ? `
      <div class="file-change-summary-list">
        ${changes.slice(0, 4).map((change) => {
          const info = patchKindInfo(change?.kind);
          return `<span class="file-change-chip kind-${escAttr(info.type)}"><b>${esc(info.label)}</b><code>${esc(String(change?.path || "").split("/").pop() || change?.path || "")}</code></span>`;
        }).join("")}
        ${changes.length > 4 ? `<span class="file-change-more">+${changes.length - 4}</span>` : ""}
      </div>
    ` : "";
    const diffHtml = changes.length ? `
      <details class="activity-details" ${(transcriptDetailsExpanded || status === "failed") ? "open" : ""}>
        <summary>查看 ${changes.length} 个文件差异</summary>
        <div class="file-change-list">
          ${changes.map((change) => {
            const info = patchKindInfo(change?.kind);
            const path = String(change?.path || "");
            return `
              <div class="file-change-card">
                <div class="file-change-head">
                  <span class="file-kind-badge kind-${escAttr(info.type)}">${esc(info.label)}</span>
                  <button class="file-change-path file-preview-link" data-action="openPreview" data-path="${escAttr(path)}" data-root="${escAttr(state.selectedThread?.cwd || "")}" title="在右侧预览 ${escAttr(path)}">${esc(path)}</button>
                  ${info.movePath ? `<span class="file-change-move">→ ${esc(info.movePath)}</span>` : ""}
                </div>
                <pre class="diff-pre">${change?.diff ? renderDiffText(change.diff) : '<span class="diff-line diff-empty">（无差异内容）</span>'}</pre>
              </div>
            `;
          }).join("")}
        </div>
      </details>
    ` : "";
    const patchOutput = String(item?._output || "");
    const body = `
      ${fileSummary}
      ${diffHtml}
      ${patchOutput ? renderExpandableActivityText(patchOutput, { open: status === "failed" }) : ""}
      ${!changes.length && status === "inProgress" ? '<div class="activity-running">正在生成文件补丁...</div>' : ""}
    `;
    return renderActivityShell(item, {
      kind: "file",
      status,
      title,
      body,
    });
  }

  function extractMcpResultText(result) {
    if (!result) return "";
    if (typeof result === "string") return result;
    const blocks = Array.isArray(result?.content) ? result.content : [];
    if (!blocks.length) return "";
    return blocks.map((block) => {
      if (typeof block === "string") return block;
      if (block?.type === "text" && typeof block.text === "string") return block.text;
      if (block?.type === "image") return "[图片]";
      if (block?.type === "audio") return "[音频]";
      if (block?.type === "resource") return `[资源] ${block?.resource?.uri || ""}`.trim();
      return transcriptJSON(block);
    }).filter(Boolean).join("\n");
  }

  function renderMcpToolCallTranscriptItem(item) {
    const status = transcriptStatus(item);
    const server = String(item?.server || "MCP");
    const tool = String(item?.tool || "tool");
    const running = status === "inProgress";
    const progress = String(item?._progress || "");
    const errorMessage = String(item?.error?.message || "");
    const resultText = extractMcpResultText(item?.result);
    const details = [];
    if (item?.arguments !== undefined) details.push(`<div class="activity-section-label">参数</div><pre class="activity-pre">${esc(transcriptJSON(item.arguments))}</pre>`);
    if (item?.result !== undefined && item?.result !== null) details.push(`<div class="activity-section-label">结果</div><pre class="activity-pre">${esc(transcriptJSON(item.result))}</pre>`);
    if (errorMessage) details.push(`<div class="activity-section-label">错误</div><pre class="activity-pre activity-error-pre">${esc(errorMessage)}</pre>`);
    const duration = formatDuration(item?.durationMs);
    if (duration) details.push(`<div class="activity-meta-row"><span class="activity-meta-item">${esc(duration)}</span></div>`);
    const body = `
      ${progress && running ? `<div class="mcp-progress"><span class="spinner mini-spinner"></span><span>${esc(progress)}</span></div>` : ""}
      ${errorMessage ? `<div class="activity-error">${esc(errorMessage)}</div>` : ""}
      ${resultText ? renderExpandableActivityText(resultText, { open: status === "failed" }) : ""}
      ${details.length ? `<details class="activity-details" ${transcriptDetailsExpanded ? "open" : ""}><summary>查看调用详情</summary>${details.join("")}</details>` : ""}
    `;
    return renderActivityShell(item, {
      kind: "mcp",
      status,
      title: `${running ? "正在调用" : "已调用"} <code>${esc(server)}.${esc(tool)}</code>`,
      body,
    });
  }

  function renderDynamicToolCallTranscriptItem(item) {
    const status = transcriptStatus(item);
    const tool = String(item?.tool || "tool");
    const namespace = String(item?.namespace || "");
    const fullName = namespace ? `${namespace}.${tool}` : tool;
    const items = Array.isArray(item?.contentItems) ? item.contentItems : [];
    const itemText = items.map((entry) => entry?.text || entry?.imageUrl || entry?.audioUrl || transcriptJSON(entry)).filter(Boolean).join("\n");
    const body = `
      ${itemText ? renderExpandableActivityText(itemText) : ""}
      <details class="activity-details" ${transcriptDetailsExpanded ? "open" : ""}>
        <summary>查看工具调用详情</summary>
        <div class="activity-section-label">参数</div><pre class="activity-pre">${esc(transcriptJSON(item?.arguments))}</pre>
        ${items.length ? `<div class="activity-section-label">输出</div><pre class="activity-pre">${esc(transcriptJSON(items))}</pre>` : ""}
      </details>
    `;
    return renderActivityShell(item, {
      kind: "tool",
      status,
      title: `${status === "inProgress" ? "正在调用" : "已调用"} <code>${esc(fullName)}</code>`,
      body,
    });
  }

  function renderCollabAgentTranscriptItem(item) {
    const status = transcriptStatus(item);
    const tool = String(item?.tool || "agent");
    const receivers = Array.isArray(item?.receiverThreadIds) ? item.receiverThreadIds : [];
    const prompt = String(item?.prompt || "");
    const model = String(item?.model || "");
    const states = item?.agentsStates && typeof item.agentsStates === "object" ? item.agentsStates : null;
    const body = `
      ${prompt ? `<div class="activity-section-label">提示词</div><div class="activity-prose">${renderMarkdown(prompt, { visualizations: false })}</div>` : ""}
      <div class="activity-meta-row">
        ${model ? `<span class="activity-meta-item">模型 ${esc(model)}</span>` : ""}
        ${receivers.length ? `<span class="activity-meta-item">${receivers.length} 个目标智能体</span>` : ""}
      </div>
      ${states ? `<details class="activity-details" ${transcriptDetailsExpanded ? "open" : ""}><summary>查看子智能体状态</summary><pre class="activity-pre">${esc(transcriptJSON(states))}</pre></details>` : ""}
    `;
    return renderActivityShell(item, {
      kind: "agent",
      status,
      title: `${status === "inProgress" ? "正在调用协作智能体" : "已调用协作智能体"} <code>${esc(tool)}</code>`,
      body,
    });
  }

  function renderSubAgentActivityTranscriptItem(item) {
    const status = item?.kind === "completed" ? "completed" : (item?.kind === "interrupted" ? "declined" : "inProgress");
    const body = `
      <div class="activity-meta-row">
        ${item?.agentPath ? `<span class="activity-meta-item">${esc(item.agentPath)}</span>` : ""}
        ${item?.model ? `<span class="activity-meta-item">${esc(item.model)}</span>` : ""}
        ${item?.reasoningEffort ? `<span class="activity-meta-item">${esc(reasoningLabel(item.reasoningEffort))}</span>` : ""}
      </div>
    `;
    return renderActivityShell(item, {
      kind: "agent",
      status,
      title: status === "inProgress" ? "正在运行子智能体" : `子智能体${item?.kind ? ` · ${esc(item.kind)}` : ""}`,
      body,
    });
  }

  function webSearchSummary(item) {
    const action = item?.action || {};
    if (action.type === "openPage") return action.url ? `打开页面 ${action.url}` : "打开页面";
    if (action.type === "findInPage") {
      const pattern = action.pattern ? `“${action.pattern}”` : "";
      const url = action.url ? ` · ${action.url}` : "";
      return `在页面搜索 ${pattern}${url}`.trim();
    }
    if (action.type === "search") {
      const query = action.query || (Array.isArray(action.queries) ? action.queries.join("、") : "");
      return query ? `搜索网页 ${query}` : "搜索网页";
    }
    return item?.query ? `搜索网页 ${item.query}` : "浏览网页";
  }

  function renderWebSearchTranscriptItem(item) {
    const status = transcriptStatus(item);
    const summary = webSearchSummary(item);
    const results = Array.isArray(item?.results) ? item.results : [];
    const resultHtml = results.length ? `
      <details class="activity-details" ${transcriptDetailsExpanded ? "open" : ""}>
        <summary>查看 ${results.length} 条搜索结果</summary>
        <div class="search-result-list">
          ${results.map((result) => {
            const url = typeof result?.url === "string" ? safeMarkdownURL(result.url) : "";
            const title = result?.title || result?.name || url || "搜索结果";
            const snippet = result?.snippet || result?.description || result?.text || "";
            return `<div class="search-result-item">${url ? `<a class="md-link" role="link" tabindex="0" data-action="openExternalURL" data-url="${escAttr(url)}">${esc(title)}</a>` : `<strong>${esc(title)}</strong>`}${snippet ? `<p>${esc(snippet)}</p>` : ""}</div>`;
          }).join("")}
        </div>
      </details>
    ` : "";
    return renderActivityShell(item, {
      kind: "web",
      status,
      title: `${status === "inProgress" ? "正在" : ""}${esc(summary)}`,
      body: resultHtml,
    });
  }

  function renderImageViewTranscriptItem(item) {
    const path = String(item?.path || "");
    const root = state.selectedThread?.cwd || "";
    const body = path ? `<div class="image-path-row"><code>${esc(path)}</code><button class="ghost-btn" data-action="openPreview" data-path="${escAttr(path)}" data-root="${escAttr(root)}">预览图片</button><button class="ghost-btn" data-action="revealPath" data-path="${escAttr(path)}" data-root="${escAttr(root)}">在 Finder 中显示</button></div>` : "";
    return renderActivityShell(item, {
      kind: "image",
      status: transcriptStatus(item),
      title: "已查看图片",
      body,
    });
  }

  function renderImageGenerationTranscriptItem(item) {
    const status = transcriptStatus(item);
    const failed = status === "failed" || String(item?.status || "") === "failed";
    const failure = String(item?.failure?.message || item?.error || "");
    const prompt = String(item?.revisedPrompt || "");
    const savedPath = String(item?.savedPath || item?.savedPathDisplay || "");
    let imageSource = "";
    const candidate = typeof item?.result === "string"
      ? item.result
      : (typeof item?.result?.result === "string" ? item.result.result : "");
    if (/^(?:data:image\/|https?:\/\/)/i.test(candidate)) imageSource = candidate;
    const body = `
      ${imageSource ? `<img class="generated-image" src="${escAttr(imageSource)}" alt="${escAttr(prompt || "生成的图片")}" />` : ""}
      ${prompt ? `<div class="generated-prompt">${esc(prompt)}</div>` : ""}
      ${failure ? `<div class="activity-error">${esc(failure)}</div>` : ""}
      ${savedPath ? `<div class="image-path-row"><code>${esc(savedPath)}</code><button class="ghost-btn" data-action="openPreview" data-path="${escAttr(savedPath)}" data-root="${escAttr(state.selectedThread?.cwd || "")}">预览图片</button><button class="ghost-btn" data-action="revealPath" data-path="${escAttr(savedPath)}">在 Finder 中显示</button></div>` : ""}
      ${!imageSource && !failure && status === "inProgress" ? '<div class="activity-running">正在生成图片...</div>' : ""}
    `;
    return renderActivityShell(item, {
      kind: "image",
      status,
      title: failed ? "图片生成失败" : (status === "inProgress" ? "正在生成图片" : "已生成图片"),
      body,
    });
  }

  function renderHookRunTranscriptItem(item) {
    const run = item?.run && typeof item.run === "object" ? item.run : {};
    const status = transcriptStatus(item);
    const entries = Array.isArray(run.entries) ? run.entries : [];
    const subtitle = [run.eventName, run.status, formatDuration(run.durationMs)].filter(Boolean).join(" · ");
    const body = entries.length ? `
      <details class="activity-details" ${transcriptDetailsExpanded ? "open" : ""}>
        <summary>查看 Hook 输出</summary>
        <pre class="activity-pre">${esc(transcriptJSON(entries))}</pre>
      </details>
    ` : "";
    return renderActivityShell(item, {
      kind: "hook",
      status,
      title: status === "inProgress" ? "正在运行 Hook" : "已运行 Hook",
      subtitle: subtitle ? `<span>${esc(subtitle)}</span>` : "",
      body,
    });
  }

  function renderTranscriptNotice(item) {
    const level = String(item?.level || "info");
    return `
      <div class="transcript-notice notice-${escAttr(level)}">
        ${icons[level === "error" ? "alert" : "info"]}
        <span>${esc(item?.message || "")}</span>
      </div>
    `;
  }

  function renderFunctionCallOutputTranscriptItem(item) {
    const output = typeof item?.output === "string"
      ? item.output
      : (typeof item?.output?.text === "string" ? item.output.text : "");
    if (!output) return "";
    const delegated = item?.kind === "delegation" ||
      ["create_thread", "send_message_to_thread"].includes(String(item?.name || ""));
    if (!delegated) return "";
    const match = /<codex_delegation>\s*<source_thread_id>([\s\S]*?)<\/source_thread_id>\s*<input>([\s\S]*?)<\/input>\s*<\/codex_delegation>/.exec(output);
    const heading = match ? `来自任务 ${match[1].trim()}` : "Codex 委派提示";
    const body = (match ? match[2] : output)
      .replaceAll("&lt;", "<")
      .replaceAll("&gt;", ">")
      .replaceAll("&amp;", "&");
    return renderActivityShell(item, {
      kind: "delegation",
      status: "completed",
      title: esc(heading),
      body: `<div class="activity-prose markdown-body">${renderMarkdown(body, { visualizations: false })}</div>`,
    });
  }

  function renderGenericTranscriptItem(item) {
    const json = transcriptJSON(item);
    return `
      <div class="transcript-cell generic-cell">
        <details class="activity-disclosure" ${transcriptDetailsExpanded ? "open" : ""}>
          <summary class="activity-summary">
            ${activityMarker(transcriptStatus(item))}
            <span class="activity-title">${esc(item?.type || "item")}</span>
            <span class="activity-summary-preview">${esc(String(item?.id || ""))}</span>
            <span class="activity-chevron">›</span>
          </summary>
          <div class="activity-body"><pre class="activity-pre">${esc(json)}</pre></div>
        </details>
      </div>
    `;
  }

  function renderTranscriptItem(item) {
    switch (item?.type) {
      case "userMessage": return renderUserTranscriptItem(item);
      case "agentMessage": return renderAgentTranscriptItem(item);
      case "reasoning": return renderReasoningTranscriptItem(item);
      case "plan": return renderPlanTranscriptItem(item);
      case "turnPlan": return renderTurnPlanTranscriptItem(item);
      case "commandExecution": return renderCommandTranscriptItem(item);
      case "fileChange": return renderFileChangeTranscriptItem(item);
      case "mcpToolCall": return renderMcpToolCallTranscriptItem(item);
      case "dynamicToolCall": return renderDynamicToolCallTranscriptItem(item);
      case "collabAgentToolCall": return renderCollabAgentTranscriptItem(item);
      case "subAgentActivity": return renderSubAgentActivityTranscriptItem(item);
      case "webSearch": return renderWebSearchTranscriptItem(item);
      case "imageView": return renderImageViewTranscriptItem(item);
      case "imageGeneration": return renderImageGenerationTranscriptItem(item);
      case "contextCompaction":
        return renderActivityShell(item, { kind: "compact", status: transcriptStatus(item), title: "压缩会话上下文" });
      case "enteredReviewMode":
        return renderActivityShell(item, { kind: "review", status: "completed", title: "进入代码审查模式", body: item?.review ? `<div class="activity-prose">${renderMarkdown(String(item.review), { visualizations: false })}</div>` : "" });
      case "exitedReviewMode":
        return renderActivityShell(item, { kind: "review", status: "completed", title: "退出代码审查模式" });
      case "hookRun": return renderHookRunTranscriptItem(item);
      case "functionCallOutput": return renderFunctionCallOutputTranscriptItem(item);
      case "hookPrompt": return "";
      case "notice": return renderTranscriptNotice(item);
      case "sleep":
        return renderActivityShell(item, { kind: "sleep", status: transcriptStatus(item), title: "等待" });
      default:
        return renderGenericTranscriptItem(item);
    }
  }

  function currentSelectedRuntime() {
    return (state.runtimes || []).find((runtime) => runtime.threadId === state.selectedThreadID) || null;
  }

  function turnActivityState(items, turnStatus, runtime) {
    const statuses = items.map((item) => transcriptStatus(item));
    const normalizedTurnStatus = String(turnStatus || "").toLowerCase();
    const explicitTurnStatus = normalizedTurnStatus.length > 0;
    const terminalTurn = ["completed", "failed", "interrupted", "cancelled", "canceled"].includes(normalizedTurnStatus);
    const stopped = normalizedTurnStatus === "interrupted" || normalizedTurnStatus === "cancelled" || normalizedTurnStatus === "canceled" ||
      (!explicitTurnStatus && (statuses.includes("declined") || items.some((item) => item?._turnStatus === "interrupted")));
    const failed = normalizedTurnStatus === "failed" ||
      (!explicitTurnStatus && (statuses.includes("failed") || items.some((item) => item?._turnStatus === "failed")));
    const turnId = String(items.find((item) => item?._turnId || item?.turnId)?._turnId ||
      items.find((item) => item?.turnId)?.turnId || "");
    const streaming = items.some((item) => item?._streaming);
    const statusLooksActive = statuses.some((status) => status === "inProgress" || status === "in_progress" || status === "running");
    const runtimeMatchesTurn = !turnId || runtime?.activeTurnId === turnId || !runtime?.activeTurnId;
    const running = !terminalTurn && (
      Boolean(runtime?.isRunning && runtimeMatchesTurn) ||
      turnStatus === "inProgress" || turnStatus === "in_progress" ||
      (!runtime && (statusLooksActive || streaming))
    );
    if (stopped) return "stopped";
    if (running) return "working";
    if (failed) return "failed";
    return "worked";
  }

  function turnActivityStart(items, runtime = null) {
    const starts = items
      .map((item) => Number(item?._turnStartedAtMs || item?.startedAtMs || 0))
      .filter((value) => value > 0);
    if (starts.length) return Math.min(...starts);
    const runtimeStart = Number(runtime?.turnStartedAtMs || 0);
    return runtimeStart > 0 ? runtimeStart : 0;
  }

  function turnActivityDuration(items, running, runtime = null) {
    const explicit = items.find((item) => Number.isFinite(Number(item?._turnDurationMs))) ? Number(items.find((item) => Number.isFinite(Number(item?._turnDurationMs)))._turnDurationMs) : null;
    if (explicit && explicit > 0) return explicit;
    const ends = items.map((item) => Number(item?._turnCompletedAtMs || item?.completedAtMs || 0)).filter((value) => value > 0);
    const startedAt = turnActivityStart(items, runtime);
    const completedAt = ends.length ? Math.max(...ends) : (running ? Date.now() : 0);
    if (startedAt && completedAt >= startedAt) return completedAt - startedAt;
    return 0;
  }

  function turnActivityLabel(status, elapsedMs) {
    const duration = formatCodexDuration(elapsedMs);
    if (status === "working") return duration && elapsedMs > 0 ? `正在工作 ${duration}` : "正在工作";
    if (status === "stopped") return duration && elapsedMs > 0 ? `你已停止 ${duration}` : "你已停止";
    if (status === "failed") return duration && elapsedMs > 0 ? `执行失败 ${duration}` : "执行失败";
    return duration && elapsedMs > 0 ? `已工作 ${duration}` : "已工作";
  }

  function renderLegacyTurnActivityGroup(items, runtime) {
    if (!items.length) return "";
    const turnStatus = items.find((item) => item?._turnStatus)?._turnStatus || "";
    const status = turnActivityState(items, turnStatus, runtime);
    const elapsed = turnActivityDuration(items, status === "working");
    const duration = formatCodexDuration(elapsed);
    let label = "已工作";
    if (status === "working") label = elapsed > 0 ? `正在工作 ${duration}` : "正在工作";
    else if (status === "stopped") label = elapsed > 0 ? `你已停止 · ${duration}` : "你已停止";
    else if (status === "failed") label = elapsed > 0 ? `执行失败 · ${duration}` : "执行失败";
    else label = elapsed > 0 ? `已工作 ${duration}` : "已工作";
    const marker = status === "working"
      ? '<span class="spinner mini-spinner"></span>'
      : (status === "failed" ? '<span class="activity-marker failed">✕</span>' : (status === "stopped" ? '<span class="activity-marker stopped">■</span>' : '<span class="activity-marker completed">✓</span>'));
    const details = items.map(renderTranscriptItem).filter(Boolean).join("");
    return `
      <div class="transcript-cell codex-turn-activity status-${escAttr(status)}">
        <details class="codex-turn-activity-disclosure">
          <summary class="codex-turn-activity-summary">
            <span class="codex-turn-activity-marker">${marker}</span>
            <span class="codex-turn-activity-label">${esc(label)}</span>
            <span class="codex-turn-activity-chevron">${icons.chevronRight}</span>
          </summary>
          <div class="codex-turn-activity-items">${details}</div>
        </details>
      </div>
    `;
  }

  function renderTurnChangesCard(fileItems, turnKey) {
    const changes = [];
    const patches = [];
    for (const item of fileItems) {
      if (Array.isArray(item?.changes)) changes.push(...item.changes);
      if (item?._output) patches.push(String(item._output));
    }
    if (!changes.length) return "";
    const unique = new Map();
    for (const change of changes) {
      const path = String(change?.path || change?.movePath || "");
      if (!path) continue;
      unique.set(path, change);
    }
    const files = [...unique.entries()].map(([path, change]) => ({ path, change }));
    if (!files.length) return "";
    turnChangeRegistry.set(turnKey, { files, patch: patches.join("\n") });
    const label = files.length === 1 ? "编辑了 1 个文件" : `编辑了 ${files.length} 个文件`;
    return `
      <button class="codex-turn-changes-card" data-action="openTurnDiff" data-turn-key="${escAttr(turnKey)}">
        <span class="codex-turn-changes-icon">${icons.file}</span>
        <span class="codex-turn-changes-copy">
          <span class="codex-turn-changes-title">${esc(label)}</span>
          <span class="codex-turn-changes-files">${esc(files.slice(0, 2).map((entry) => entry.path.split("/").pop()).join("、"))}${files.length > 2 ? ` +${files.length - 2}` : ""}</span>
        </span>
        <span class="codex-turn-changes-action">查看更改 ${icons.arrowRight}</span>
      </button>
    `;
  }

  function renderLegacyTranscript(transcript) {
    turnChangeRegistry.clear();
    const runtime = currentSelectedRuntime();
    const buckets = [];
    let current = null;
    transcript.forEach((item, index) => {
      if (!item || !item.type) return;
      if (item.type === "userMessage") {
        current = { user: item, items: [], key: `turn-${index}` };
        buckets.push(current);
        return;
      }
      if (!current) {
        current = { user: null, items: [], key: `turn-${index}` };
        buckets.push(current);
      }
      current.items.push(item);
    });
    let output = "";
    for (const bucket of buckets) {
      if (bucket.user) {
        const userHtml = renderUserTranscriptItem(bucket.user);
        if (userHtml) output += userHtml;
      }
      const turnID = bucket.items.find((item) => item?._turnId || item?.turnId)?._turnId ||
        bucket.items.find((item) => item?.turnId)?.turnId || "";
      const turnKey = turnID || bucket.key;
      const workBuffer = [];
      const fileChanges = [];
      const flushWork = () => {
        if (!workBuffer.length) return;
        output += renderTurnActivityGroup(workBuffer.splice(0), runtime);
      };
      for (const item of bucket.items) {
        if (item.type === "notice") {
          flushWork();
          const html = renderTranscriptNotice(item);
          if (html) output += html;
          continue;
        }
        if (item.type === "agentMessage" && item.phase !== "commentary") {
          flushWork();
          const html = renderAgentTranscriptItem(item);
          if (html) output += html;
          continue;
        }
        if (isCodexWorkItem(item)) {
          if (item.type === "fileChange") fileChanges.push(item);
          workBuffer.push(item);
          continue;
        }
        flushWork();
        const html = renderTranscriptItem(item);
        if (html) output += html;
      }
      flushWork();
      const changesCard = renderTurnChangesCard(fileChanges, turnKey);
      if (changesCard) output += changesCard;
    }
    return output;
  }

  function persistSummaryPanelOpen() {
    try { localStorage.setItem("local.chatgpt.plus.summary-panel-open", summaryPanelOpen ? "1" : "0"); } catch (_) {}
  }

  function previewFileKind(pathOrExtension) {
    const raw = String(pathOrExtension || "");
    const ext = raw.includes(".") ? (raw.split(".").pop() || "").toLowerCase() : raw.toLowerCase();
    if (["md", "markdown", "mdx"].includes(ext)) return "markdown";
    if (["html", "htm", "xhtml"].includes(ext)) return "site";
    if (["png", "jpg", "jpeg", "gif", "webp", "bmp", "tif", "tiff", "svg", "heic", "avif"].includes(ext)) return "image";
    if (["mp4", "mov", "m4v", "webm", "avi", "mkv"].includes(ext)) return "video";
    if (["mp3", "wav", "m4a", "aac", "flac", "ogg", "opus"].includes(ext)) return "audio";
    if (ext === "pdf") return "pdf";
    if (["csv", "tsv", "xlsx", "xls", "numbers"].includes(ext)) return "spreadsheet";
    if (["doc", "docx", "rtf", "rtfd", "odt", "ppt", "pptx", "key", "pages"].includes(ext)) return "document";
    if (["swift", "java", "kt", "js", "jsx", "ts", "tsx", "py", "go", "rs", "json", "yaml", "yml", "toml", "css", "scss", "xml", "sh", "sql"].includes(ext)) return "code";
    return "file";
  }

  function previewKindIcon(kind) {
    if (kind === "image") return icons.image;
    if (kind === "video" || kind === "audio") return icons.video;
    if (kind === "spreadsheet") return icons.table;
    if (kind === "site" || kind === "code") return icons.code;
    return icons.file;
  }

  function formatFileSize(bytes) {
    const value = Number(bytes || 0);
    if (!Number.isFinite(value) || value <= 0) return "";
    if (value < 1024) return `${value} B`;
    if (value < 1024 * 1024) return `${(value / 1024).toFixed(value < 10240 ? 1 : 0)} KB`;
    return `${(value / (1024 * 1024)).toFixed(1)} MB`;
  }

  function collectPreviewOutputs(thread, transcript, messages) {
    const root = String(thread?.cwd || "");
    const outputs = new Map();
    const add = (rawPath, source = "") => {
      if (!rawPath) return;
      const absolute = resolveLocalPreviewPath(rawPath, root);
      if (!absolute) return;
      const previous = outputs.get(absolute);
      if (previous) {
        if (source && !previous.source) previous.source = source;
        return;
      }
      const name = rawPath.split("/").filter(Boolean).pop() || rawPath;
      outputs.set(absolute, {
        path: rawPath,
        absolutePath: absolute,
        root,
        name,
        kind: previewFileKind(name),
        source,
      });
    };
    const scanMarkdownFiles = (text) => {
      const source = String(text || "");
      const regex = /!?\[[^\]]*\]\(([^)\s]+)\)/g;
      let match;
      while ((match = regex.exec(source))) {
        const target = localPreviewTarget(match[1], root);
        if (target?.kind === "local") add(target.path, "回复中的文件");
      }
    };
    const items = Array.isArray(transcript) ? transcript : [];
    for (const item of items) {
      if (!item || !item.type) continue;
      if (item.type === "fileChange") {
        const changes = Array.isArray(item.changes) ? item.changes : [];
        for (const change of changes) add(change?.path || change?.filePath, "文件改动");
        if (Array.isArray(item.paths)) item.paths.forEach((path) => add(path, "文件改动"));
        if (item.path) add(item.path, "文件改动");
      } else if (item.type === "imageGeneration") {
        add(item.savedPath || item.savedPathDisplay, "图片生成");
      } else if (item.type === "image" || item.type === "localImage") {
        add(item.path, "图片");
      } else if (item.type === "agentMessage") {
        scanMarkdownFiles(item.text);
      }
    }
    for (const message of (Array.isArray(messages) ? messages : [])) {
      if (message?.role === "assistant") scanMarkdownFiles(message.text);
    }
    return Array.from(outputs.values()).slice(0, 60);
  }

  function renderPreviewPanelBody() {
    const preview = previewPanel;
    if (!preview) return "";
    if (preview.loading) {
      return `
        <div class="preview-loading" aria-label="正在加载预览">
          ${skeletonLine("54%", 16)}
          <div class="skeleton preview-skeleton-block"></div>
          ${skeletonLine("92%", 13)}
          ${skeletonLine("78%", 13)}
        </div>
      `;
    }
    if (preview.error) {
      return `<div class="preview-error">${icons.alert}<strong>无法打开预览</strong><span>${esc(preview.error)}</span></div>`;
    }
    if (preview.kind === "markdown") {
      return `<article class="markdown-body preview-markdown">${renderMarkdown(preview.content || "", { visualizations: false, baseDir: preview.root })}</article>`;
    }
    if (preview.kind === "code") {
      const language = preview.language || preview.extension || "text";
      return `
        <div class="preview-code-meta"><span>${esc(language)}</span><span>${esc(formatFileSize(preview.fileSize))}</span></div>
        <pre class="preview-code-body"><code>${esc(preview.content || "")}</code></pre>
      `;
    }
    if (preview.kind === "image" && preview.previewUrl) {
      return `<div class="preview-media-wrap"><img class="preview-image" src="${escAttr(preview.previewUrl)}" alt="${escAttr(preview.title)}" /></div>`;
    }
    if (preview.kind === "video" && preview.previewUrl) {
      return `<div class="preview-media-wrap dark"><video class="preview-video" controls preload="metadata" src="${escAttr(preview.previewUrl)}"></video></div>`;
    }
    if (preview.kind === "audio" && preview.previewUrl) {
      return `<div class="preview-audio-card">${icons.waveform}<audio controls preload="metadata" src="${escAttr(preview.previewUrl)}"></audio></div>`;
    }
    if ((preview.kind === "site" || preview.kind === "pdf") && preview.previewUrl) {
      return `<iframe id="preview-live-frame" class="preview-frame ${preview.kind === "site" ? "site-frame" : "pdf-frame"}" src="${escAttr(preview.previewUrl)}" title="${escAttr(preview.title)}" sandbox="${preview.kind === "site" ? "allow-scripts allow-forms allow-modals allow-popups allow-same-origin" : ""}"></iframe>`;
    }
    if ((preview.kind === "document" || preview.kind === "spreadsheet") && preview.html) {
      const frameClass = preview.kind === "document" ? "document-frame" : "spreadsheet-frame";
      return `<iframe id="preview-document-frame" class="preview-frame ${frameClass}" sandbox="" title="${escAttr(preview.title)}"></iframe>`;
    }
    return `
      <div class="preview-unsupported">
        ${previewKindIcon(preview.kind)}
        <strong>${esc(preview.title)}</strong>
        <span>当前格式不能内嵌预览，可使用“在默认应用中打开”。</span>
        ${preview.fileSize ? `<small>${esc(formatFileSize(preview.fileSize))}</small>` : ""}
      </div>
    `;
  }

  function collectSummaryOutputItems(thread) {
    const root = String(thread?.cwd || "");
    const outputs = new Map();
    for (const output of collectPreviewOutputs(thread, state.transcript, state.messages)) {
      const key = output.absolutePath ? `file:${output.absolutePath}` : `file:${output.path}`;
      outputs.set(key, output);
    }
    const scanUrls = (text) => {
      const source = String(text || "");
      const pattern = /(?:https?:\/\/|(?:127\.0\.0\.1|localhost)(?::\d+)?)(?:[^\s<>"'`)\]]+)/g;
      let match;
      while ((match = pattern.exec(source))) {
        let raw = match[0].replace(/[.,;:!?，。；：！？]+$/g, "");
        if (!raw) continue;
        const absolute = /^https?:\/\//i.test(raw) ? raw : `http://${raw}`;
        let parsed;
        try { parsed = new URL(absolute); } catch (_) { continue; }
        if (!["http:", "https:"].includes(parsed.protocol)) continue;
        const key = `url:${parsed.toString()}`;
        if (outputs.has(key)) continue;
        const label = /^(127\.0\.0\.1|localhost)$/i.test(parsed.hostname)
          ? `${parsed.host}${parsed.pathname}${parsed.search}${parsed.hash}`
          : parsed.toString();
        outputs.set(key, {
          kind: "site",
          name: label,
          url: parsed.toString(),
          path: parsed.toString(),
          root,
          source: "链接",
        });
      }
    };
    for (const item of (state.transcript || [])) {
      if (item?.type === "agentMessage") scanUrls(item.text);
    }
    for (const message of (state.messages || [])) {
      if (message?.role === "assistant") scanUrls(message.text);
    }
    return Array.from(outputs.values()).slice(0, 8);
  }

  function collectSummarySources(thread) {
    const root = String(thread?.cwd || "");
    const sources = new Map();
    const add = (block) => {
      if (!block || !block.type || block.type === "text" || block.type === "input_text") return;
      const item = normalizeTranscriptAttachment(block || {});
      if (!item || item.kind === "skill" || item.kind === "mention") return;
      const rawPath = String(item.path || "");
      const absolutePath = rawPath ? resolveLocalPreviewPath(rawPath, root) : "";
      const url = String(item.url || "");
      if (!absolutePath && !url) return;
      const key = absolutePath || url || `${item.kind}:${item.name}`;
      if (!key || sources.has(key)) return;
      const name = String(item.name || rawPath.split("/").filter(Boolean).pop() || absolutePath.split("/").filter(Boolean).pop() || "来源");
      sources.set(key, {
        ...item,
        name,
        path: absolutePath || rawPath,
        absolutePath: absolutePath || rawPath,
        url,
        root,
      });
    };
    const scanImages = (text) => {
      const pattern = /!\[[^\]]*\]\(([^)\s]+)\)/g;
      let match;
      while ((match = pattern.exec(String(text || "")))) {
        const target = localPreviewTarget(match[1], root);
        if (target?.kind === "local") add({ type: "localImage", path: target.path });
      }
    };
    for (const item of (state.transcript || [])) {
      if (item?.type === "userMessage") {
        for (const block of (item.content || [])) add(block);
      } else if (item?.type === "imageView") {
        add({ type: "localImage", path: item.path, url: item.url });
      }
    }
    for (const message of (state.messages || [])) {
      if (message?.role === "user") scanImages(message.text);
    }
    return Array.from(sources.values()).slice(0, 24);
  }

  function renderSummaryPanelBody(_runtime, thread) {
    const outputs = collectSummaryOutputItems(thread);
    const sources = collectSummarySources(thread);
    const visibleSources = summaryShowAllSources ? sources : sources.slice(0, 4);
    const root = String(thread?.cwd || "");
    const outputHtml = outputs.map((output) => {
      if (output.url) {
        return `
          <button class="cx-summary-row" data-action="openUrlPreview" data-url="${escAttr(output.url)}" title="${escAttr(output.url)}">
            <span class="cx-summary-row-icon">${icons.globe}</span>
            <span class="cx-summary-row-label">${esc(output.name)}</span>
          </button>
        `;
      }
      const absolutePath = output.absolutePath || resolveLocalPreviewPath(output.path, output.root || root);
      return `
        <button class="cx-summary-row" data-action="openPreview" data-path="${escAttr(absolutePath || output.path)}" data-root="${escAttr(output.root || root)}" title="${escAttr(absolutePath || output.path)}">
          <span class="cx-summary-row-icon ${output.kind === "site" ? "is-web" : ""}">${output.kind === "site" ? icons.globe : previewKindIcon(output.kind)}</span>
          <span class="cx-summary-row-label">${esc(output.name)}</span>
        </button>
      `;
    }).join("");
    const sourceHtml = visibleSources.map((source) => {
      const previewSrc = attachmentPreviewSource({ ...source, kind: source.kind === "image" ? "image" : source.kind }, root);
      const icon = previewSrc
        ? `<img src="${escAttr(previewSrc)}" alt="${escAttr(source.name)}" loading="lazy" />`
        : previewKindIcon(source.kind);
      const action = source.url && !source.absolutePath
        ? `data-action="openExternalURL" data-url="${escAttr(source.url)}"`
        : `data-action="openPreview" data-path="${escAttr(source.absolutePath || source.path || "")}" data-root="${escAttr(root)}"`;
      return `
        <button class="cx-summary-row cx-summary-source-row" ${action} title="${escAttr(source.absolutePath || source.url || source.name)}">
          <span class="cx-summary-row-thumb">${icon}</span>
          <span class="cx-summary-row-label">${esc(source.name)}</span>
        </button>
      `;
    }).join("");
    const showAll = sources.length > 4 ? `
      <button class="cx-summary-show-all" data-action="toggleSummarySources" aria-expanded="${summaryShowAllSources ? "true" : "false"}">
        <span class="cx-summary-row-icon">${icons.link}</span>
        <span>${summaryShowAllSources ? "收起" : "查看全部"}</span>
      </button>
    ` : "";
    return `
      <div class="cx-summary-body">
        <section class="cx-summary-section" aria-label="输出内容">
          <div class="cx-summary-section-head">
            <span>输出内容</span>
            <button class="cx-summary-add" data-action="chooseAttachments" title="添加文件" aria-label="添加文件">${icons.plus}</button>
          </div>
          <div class="cx-summary-list">${outputHtml || '<div class="cx-summary-empty">暂无输出内容</div>'}</div>
        </section>
        <section class="cx-summary-section" aria-label="来源">
          <div class="cx-summary-section-head">
            <span>来源</span>
            <button class="cx-summary-add" data-action="chooseAttachments" title="添加来源文件" aria-label="添加来源文件">${icons.plus}</button>
          </div>
          <div class="cx-summary-list">${sourceHtml || '<div class="cx-summary-empty">暂无来源</div>'}</div>
          ${showAll}
        </section>
      </div>
    `;
  }

  function renderRightPanel(runtime, thread) {
    if (!summaryPanelOpen) {
      return `
        <button class="summary-panel-reopen" data-action="toggleSummaryPanel" title="展开摘要面板" aria-label="展开摘要面板">
          ${icons.panelRight}<span>摘要</span>
        </button>
      `;
    }
    if (previewPanel) {
      const absolutePath = resolveLocalPreviewPath(previewPanel.path, previewPanel.root);
      const isUrlPreview = Boolean(previewPanel.url);
      return `
        <aside class="task-panel right-panel preview-open" style="width:${summaryPanelWidth}px" aria-label="文件预览">
          <div class="right-panel-resizer" data-resize-panel="true" title="调整预览面板宽度"></div>
          <div class="right-panel-header">
            <div class="right-panel-heading">
              <span class="right-panel-icon">${previewKindIcon(previewPanel.kind)}</span>
              <div><div class="task-panel-title">${esc(previewPanel.title || "预览")}</div><div class="task-panel-sub">${esc(previewPanel.extension ? previewPanel.extension.toUpperCase() : "本地预览")}</div></div>
            </div>
            <div class="right-panel-actions">
              ${isUrlPreview
                ? `<button class="right-panel-action" data-action="openExternalURL" data-url="${escAttr(previewPanel.url)}" title="在浏览器中打开">${icons.globe}</button>`
                : `<button class="right-panel-action" data-action="revealPath" data-path="${escAttr(absolutePath || previewPanel.path)}" title="在 Finder 中显示">${icons.folder}</button>
                   <button class="right-panel-action" data-action="openPath" data-path="${escAttr(absolutePath || previewPanel.path)}" title="在默认应用中打开">${icons.download}</button>`}
              <button class="right-panel-action" data-action="closePreview" title="关闭预览并返回摘要">${icons.x}</button>
            </div>
          </div>
          <div class="right-panel-scroll preview-scroll">${renderPreviewPanelBody()}</div>
        </aside>
      `;
    }
    return `
      <aside class="task-panel right-panel" style="width:${summaryPanelWidth}px" aria-label="摘要">
        <div class="right-panel-resizer" data-resize-panel="true" title="调整摘要面板宽度"></div>
        <div class="right-panel-header">
          <div class="right-panel-heading"><div class="task-panel-title">摘要</div></div>
          <div class="right-panel-actions">
            <button class="right-panel-action" data-action="refreshConversationSummary" data-thread-id="${escAttr(thread.id)}" title="刷新摘要">${icons.refresh}</button>
            <button class="right-panel-action" data-action="toggleSummaryPanel" title="收起摘要">${icons.panelRight}</button>
          </div>
        </div>
        <div class="right-panel-scroll">${renderSummaryPanelBody(runtime, thread)}</div>
      </aside>
    `;
  }

  function transcriptItemRawText(item) {
    if (!item) return "";
    if (typeof item.text === "string") return item.text;
    if (Array.isArray(item.content)) {
      return item.content.map((entry) => entry?.text || `[${entry?.type || "content"}]`).join("");
    }
    if (item.summary || item.content) {
      const summary = Array.isArray(item.summary) ? item.summary.join("\n") : String(item.summary || "");
      const content = Array.isArray(item.content) ? item.content.join("\n") : String(item.content || "");
      return [summary, content].filter(Boolean).join("\n");
    }
    return "";
  }

  function codexCliText(value, maxLength = 200) {
    const normalized = String(value || "").replace(/\s+/g, " ").trim();
    if (!normalized) return "";
    return normalized.length > maxLength ? `${normalized.slice(0, maxLength - 1)}…` : normalized;
  }

  function codexCliCompactJson(value) {
    if (value === undefined || value === null) return "";
    try { return JSON.stringify(value); } catch (_) { return String(value); }
  }

  function codexCliElapsed(milliseconds) {
    const seconds = Math.max(0, Math.floor(Number(milliseconds || 0) / 1000));
    if (seconds < 60) return `${seconds}s`;
    const minutes = Math.floor(seconds / 60);
    return `${minutes}m ${String(seconds % 60).padStart(2, "0")}s`;
  }

  function codexCliMarker(status, symbol = "•") {
    const normalized = String(status || "completed");
    const kind = normalized === "inProgress" || normalized === "in_progress" || normalized === "running"
      ? "running"
      : ((normalized === "failed" || normalized === "declined") ? "failed" : "completed");
    return `<span class="codex-cli-marker ${escAttr(kind)}" aria-hidden="true">${symbol}</span>`;
  }

  function codexCliHeaderRow(markerHtml, bodyHtml) {
    return `<div class="codex-cli-row">${markerHtml}<div class="codex-cli-row-body">${bodyHtml}</div></div>`;
  }

  function codexCliBranchRow(contentHtml, options = {}) {
    const first = options.first !== false;
    const prefix = options.prefix || (first ? "└" : " ");
    return `<div class="codex-cli-output-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">${prefix}${prefix === " " ? "" : " "}</span><div class="codex-cli-output-text ${escAttr(options.className || "")}">${contentHtml}</div></div>`;
  }

  function codexCliOutputRows(output, options = {}) {
    const normalized = String(output || "").replace(/\r\n?/g, "\n").trimEnd();
    if (!normalized) {
      return options.showEmpty ? codexCliBranchRow('<span class="codex-cli-dim">(no output)</span>') : "";
    }
    const lines = normalized.split("\n");
    const limit = Math.max(1, Number(options.limit || 5));
    const preview = lines.length > limit ? lines.slice(-limit) : lines;
    const older = lines.length > limit ? lines.slice(0, -limit) : [];
    const more = older.length
      ? `<details class="codex-cli-details"><summary><span class="codex-cli-output-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">  </span><span class="codex-cli-output-text codex-cli-dim">… +${older.length} lines</span></span></summary><pre class="codex-cli-detail-pre">${esc(older.join("\n"))}</pre></details>`
      : "";
    const rows = preview.map((line, index) => codexCliBranchRow(
      esc(line || " "),
      { first: index === 0, className: options.className || "" }
    )).join("");
    return more + rows;
  }

  function codexCliCommandEntry(item) {
    const command = String(item?.command || "");
    const lines = command.replace(/\r\n?/g, "\n").split("\n");
    const firstLine = lines[0] || command;
    const continuation = lines.slice(1).filter((line) => line.length > 0);
    const status = transcriptStatus(item);
    const running = status === "inProgress" || status === "in_progress";
    const exitCode = item?.exitCode;
    const failed = status === "failed" || (exitCode !== undefined && exitCode !== null && Number(exitCode) !== 0);
    const stopped = status === "declined";
    const label = running
      ? "Running"
      : (stopped ? "Stopped" : (failed ? `Exited (status ${exitCode ?? 1})` : "Ran"));
    const marker = codexCliMarker(failed || stopped ? "failed" : (running ? "running" : "completed"), "•");
    let continuationHtml = "";
    const visibleContinuation = continuation.slice(0, 2);
    visibleContinuation.forEach((line) => {
      continuationHtml += `<div class="codex-cli-output-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">│ </span><div class="codex-cli-output-text">${esc(line)}</div></div>`;
    });
    if (continuation.length > visibleContinuation.length) {
      continuationHtml += `<details class="codex-cli-details"><summary><span class="codex-cli-output-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">│ </span><span class="codex-cli-output-text codex-cli-dim">… +${continuation.length - visibleContinuation.length} lines</span></span></summary><pre class="codex-cli-detail-pre">${esc(continuation.slice(visibleContinuation.length).join("\n"))}</pre></details>`;
    }
    const output = String(item?.aggregatedOutput || item?._output || "");
    const errorText = String(item?.error?.message || "");
    const outputHtml = running
      ? (output ? codexCliOutputRows(output, { limit: 5 }) : "")
      : codexCliOutputRows(output || errorText, { showEmpty: true, limit: 5, className: failed ? "codex-cli-error-text" : "" });
    return `<div class="codex-cli-entry codex-cli-command status-${escAttr(status)}">${codexCliHeaderRow(marker, `<strong class="codex-cli-label">${esc(label)}</strong> <code class="codex-cli-command-text">${esc(codexCliText(firstLine, 240))}</code>`)}${continuationHtml}${outputHtml}</div>`;
  }

  function codexCliDiffStats(changes) {
    let added = 0;
    let removed = 0;
    let hasDiff = false;
    for (const change of changes) {
      const diff = String(change?.diff || "");
      if (!diff) continue;
      hasDiff = true;
      for (const line of diff.split(/\r?\n/)) {
        if (line.startsWith("+") && !line.startsWith("+++")) added += 1;
        if (line.startsWith("-") && !line.startsWith("---")) removed += 1;
      }
    }
    return { added, removed, hasDiff };
  }

  function codexCliDiffRows(diff, limit = 3) {
    const rows = [];
    let oldLine = 0;
    let newLine = 0;
    for (const line of String(diff || "").replace(/\r\n?/g, "\n").split("\n")) {
      if (line.startsWith("@@")) {
        const match = /@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@/.exec(line);
        if (match) {
          oldLine = Number(match[1]);
          newLine = Number(match[2]);
        }
        continue;
      }
      if (line.startsWith("+++") || line.startsWith("---") || line.startsWith("diff --git")) continue;
      if (line.startsWith("+")) {
        rows.push({ number: newLine || "", kind: "add", text: `+${line.slice(1)}` });
        newLine += 1;
      } else if (line.startsWith("-")) {
        rows.push({ number: oldLine || "", kind: "remove", text: `-${line.slice(1)}` });
        oldLine += 1;
      } else if (line.startsWith(" ")) {
        rows.push({ number: newLine || oldLine || "", kind: "context", text: ` ${line.slice(1)}` });
        oldLine += 1;
        newLine += 1;
      }
    }
    return rows;
  }

  function codexCliPatchEntry(item) {
    const status = transcriptStatus(item);
    const changes = Array.isArray(item?.changes) ? item.changes : [];
    const error = String(item?._output || item?.error?.message || "");
    if (status === "failed" && !changes.length) {
      return `<div class="codex-cli-entry codex-cli-edit status-failed">${codexCliHeaderRow(codexCliMarker("failed", "✘"), '<strong class="codex-cli-label">Failed to apply patch</strong>')}${codexCliOutputRows(error || item?.error?.message || "error details unavailable", { showEmpty: true, limit: 5, className: "codex-cli-error-text" })}</div>`;
    }
    const stats = codexCliDiffStats(changes);
    const title = changes.length <= 1
      ? `Edited ${String(changes[0]?.path || "file").split("/").pop() || changes[0]?.path || "file"}`
      : `Edited ${changes.length} files`;
    const totalLabel = stats.hasDiff ? `${title} <span class="codex-cli-diff-stat">(+${stats.added} -${stats.removed})</span>` : title;
    let remainingPreview = 5;
    const filesHtml = changes.map((change) => {
      const path = String(change?.path || change?.movePath || "file");
      const diffRows = codexCliDiffRows(change?.diff || "");
      const previewRows = diffRows.slice(0, Math.min(3, remainingPreview));
      remainingPreview = Math.max(0, remainingPreview - previewRows.length);
      const fileStats = codexCliDiffStats([change]);
      const statText = fileStats.hasDiff ? ` <span class="codex-cli-diff-stat">(+${fileStats.added} -${fileStats.removed})</span>` : "";
      const previewHtml = previewRows.map((row, index) => `<div class="codex-cli-diff-line"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">${changes.length === 1 && index === 0 ? "└ " : "  "}</span><span class="codex-cli-diff-number">${esc(row.number)}</span><span class="codex-cli-diff-${escAttr(row.kind)}">${esc(row.text)}</span></div>`).join("");
      const rest = diffRows.slice(previewRows.length);
      const restHtml = rest.length
        ? `<details class="codex-cli-details"><summary><span class="codex-cli-output-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">  </span><span class="codex-cli-output-text codex-cli-dim">… +${rest.length} diff lines</span></span></summary><pre class="codex-cli-detail-pre">${esc(rest.map((row) => `${String(row.number).padStart(4)} ${row.text}`).join("\n"))}</pre></details>`
        : "";
      const pathRow = changes.length === 1
        ? (previewRows.length || rest.length ? "" : codexCliBranchRow(`<span class="codex-cli-patch-path">${esc(path.split("/").pop() || path)}</span>${statText}`))
        : codexCliBranchRow(`<span class="codex-cli-patch-path">${esc(path.split("/").pop() || path)}</span>${statText}`);
      return `<div class="codex-cli-patch-file">${pathRow}${previewHtml}${restHtml}</div>`;
    }).join("");
    const outputHtml = !changes.length && error ? codexCliOutputRows(error, { limit: 5 }) : "";
    return `<div class="codex-cli-entry codex-cli-edit status-${escAttr(status)}">${codexCliHeaderRow(codexCliMarker(status === "failed" ? "failed" : status === "inProgress" || status === "in_progress" ? "running" : "completed", status === "failed" ? "✘" : "•"), `<strong class="codex-cli-label">${totalLabel}</strong>`)}${filesHtml}${outputHtml}</div>`;
  }

  function codexCliPlanEntry(item) {
    if (item?.type === "plan") {
      const text = String(item?.text || transcriptItemRawText(item) || "").trim();
      const streaming = Boolean(item?._streaming);
      return `<div class="codex-cli-entry codex-cli-plan status-${streaming ? "inProgress" : "completed"}">${codexCliHeaderRow(codexCliMarker(streaming ? "running" : "completed"), '<strong class="codex-cli-label">Proposed Plan</strong>')}${text ? codexCliBranchRow(`<div class="markdown-body">${renderMarkdown(text, { visualizations: false })}</div>`) : ""}</div>`;
    }
    const plan = Array.isArray(item?.plan) ? item.plan : [];
    const completed = plan.filter((step) => step?.status === "completed").length;
    const streaming = Boolean(item?._streaming);
    const explanation = String(item?.explanation || "").trim();
    const rows = [];
    if (explanation) rows.push({ status: "note", text: explanation });
    plan.forEach((step) => rows.push({ status: String(step?.status || "pending"), text: String(step?.step || "") }));
    const rowsHtml = rows.map((row, index) => {
      const prefix = index === 0 ? "└ " : "  ";
      if (row.status === "note") {
        return `<div class="codex-cli-plan-row"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">${prefix}</span><span class="codex-cli-plan-note">${esc(row.text)}</span></div>`;
      }
      const normalizedStatus = row.status === "completed"
        ? "completed"
        : (["inProgress", "in_progress", "running"].includes(row.status) ? "inProgress" : "pending");
      const marker = normalizedStatus === "completed" ? "✔" : "□";
      return `<div class="codex-cli-plan-row status-${escAttr(normalizedStatus)}"><span class="codex-cli-leading">  </span><span class="codex-cli-branch" aria-hidden="true">${prefix}</span><span class="codex-cli-plan-check" aria-hidden="true">${marker}</span><span class="codex-cli-plan-text">${esc(row.text)}</span></div>`;
    }).join("");
    const empty = rows.length ? "" : codexCliBranchRow('<span class="codex-cli-dim">(no steps provided)</span>');
    return `<div class="codex-cli-entry codex-cli-plan status-${streaming ? "inProgress" : "completed"}">${codexCliHeaderRow(codexCliMarker(streaming ? "running" : "completed"), `<strong class="codex-cli-label">Updated Plan</strong> <span class="codex-cli-dim">· ${completed}/${plan.length} complete</span>`)}${rowsHtml || empty}</div>`;
  }

  function codexCliToolEntry(options) {
    const status = String(options.status || "completed");
    const running = status === "inProgress" || status === "in_progress" || status === "running";
    const failed = status === "failed" || status === "declined";
    const label = running ? "Calling" : "Called";
    const invocation = `${options.name || "tool"}${options.args ? `(${options.args})` : ""}`;
    const inline = invocation.length <= 76;
    const marker = codexCliMarker(failed ? "failed" : running ? "running" : "completed");
    const header = codexCliHeaderRow(marker, inline
      ? `<strong class="codex-cli-label">${label}</strong> <code class="codex-cli-tool-invocation">${esc(invocation)}</code>`
      : `<strong class="codex-cli-label">${label}</strong>`);
    const invocationRow = inline ? "" : codexCliBranchRow(`<code class="codex-cli-tool-invocation">${esc(invocation)}</code>`);
    const body = options.output || options.error || "";
    const outputHtml = body
      ? codexCliOutputRows(body, { showEmpty: true, limit: Number(options.limit || 6), className: failed ? "codex-cli-error-text" : "" })
      : "";
    return `<div class="codex-cli-entry codex-cli-${escAttr(options.kind || "tool")} status-${escAttr(status)}">${header}${invocationRow}${outputHtml}</div>`;
  }

  function codexCliNoticeEntry(message, level = "info") {
    const normalizedLevel = String(level || "info").toLowerCase();
    if (/任务已中断|conversation interrupted/i.test(String(message || ""))) {
      return `<div class="codex-cli-entry codex-cli-notice notice-warning">${codexCliHeaderRow('<span class="codex-cli-marker failed" aria-hidden="true">■</span>', '<strong class="codex-cli-label">Conversation interrupted</strong>')}</div>`;
    }
    if (normalizedLevel === "error") {
      return `<div class="codex-cli-entry codex-cli-notice notice-error">${codexCliHeaderRow('<span class="codex-cli-marker failed" aria-hidden="true">■</span>', esc(String(message || "Request failed")))}</div>`;
    }
    if (normalizedLevel === "warning") {
      return `<div class="codex-cli-entry codex-cli-notice notice-warning">${codexCliHeaderRow('<span class="codex-cli-marker warning" aria-hidden="true">⚠</span>', esc(String(message || "Warning")))}</div>`;
    }
    return `<div class="codex-cli-entry codex-cli-notice notice-info">${codexCliHeaderRow(codexCliMarker("completed"), `<span class="codex-cli-dim">${esc(String(message || ""))}</span>`)}</div>`;
  }

  function codexCliMessageEntry(text, options = {}) {
    const role = options.role === "user" ? "user" : "assistant";
    const marker = role === "user" ? "›" : "•";
    const body = text
      ? `<div class="codex-cli-message-body markdown-body">${renderMarkdown(text, { visualizations: role === "assistant" })}</div>`
      : '<span class="codex-cli-cursor">▌</span>';
    return `<div class="codex-cli-entry codex-cli-${role === "user" ? "user" : "message"} ${escAttr(options.className || "")}"><div class="codex-cli-row"><span class="codex-cli-marker ${role === "user" ? "prompt" : ""}" aria-hidden="true">${marker}</span><div class="codex-cli-row-body">${body}</div></div></div>`;
  }

  function renderTerminalConversation(transcript, messages, busy, runtime) {
    const blocks = [];
    if (Array.isArray(transcript) && transcript.length) {
      for (const item of transcript) {
        if (!item || !item.type) continue;
        if (item.type === "userMessage") {
          const text = String(transcriptItemRawText(item) || "").trimEnd();
          blocks.push(codexCliMessageEntry(text || "(附件消息)", { role: "user" }));
        } else if (item.type === "agentMessage") {
          const text = String(item.text || "").trim();
          if (!text && !item._streaming) continue;
          blocks.push(codexCliMessageEntry(text, {
            role: "assistant",
            className: `${item._streaming ? "streaming" : ""} ${item.phase === "commentary" ? "commentary" : ""}`,
          }));
        } else if (item.type === "reasoning") {
          const summary = Array.isArray(item.summary) ? item.summary.filter(Boolean).join("\n\n") : "";
          const content = Array.isArray(item.content) ? item.content.filter(Boolean).join("\n\n") : "";
          const thinking = summary || content || transcriptItemRawText(item);
          if (thinking) {
            blocks.push(`<div class="codex-cli-entry codex-cli-reasoning status-${item._streaming ? "inProgress" : "completed"}"><div class="codex-cli-row">${codexCliMarker(item._streaming ? "running" : "completed")}<div class="codex-cli-row-body codex-cli-dim"><div class="markdown-body">${renderMarkdown(thinking, { visualizations: false })}</div></div></div></div>`);
          }
        } else if (item.type === "commandExecution") {
          blocks.push(codexCliCommandEntry(item));
        } else if (item.type === "fileChange") {
          blocks.push(codexCliPatchEntry(item));
        } else if (item.type === "turnPlan" || item.type === "plan") {
          blocks.push(codexCliPlanEntry(item));
        } else if (item.type === "contextCompaction") {
          const running = transcriptStatus(item) === "inProgress";
          blocks.push(`<div class="codex-cli-entry codex-cli-compaction status-${running ? "inProgress" : "completed"}">${codexCliHeaderRow(codexCliMarker(running ? "running" : "completed"), `<strong class="codex-cli-label">${running ? "Compacting conversation…" : "Compacted conversation"}</strong>`)}</div>`);
        } else if (item.type === "webSearch" || item.type === "webFetch") {
          const completed = transcriptStatus(item) !== "inProgress" && transcriptStatus(item) !== "in_progress";
          const detail = String(item.query || item.prompt || item.url || "").trim();
          const action = item.type === "webFetch"
            ? (completed ? "Opened" : "Opening")
            : (completed ? "Searched the web" : "Searching the web");
          const displayAction = detail && item.type === "webSearch" ? `${action} for` : action;
          blocks.push(`<div class="codex-cli-entry codex-cli-web status-${completed ? "completed" : "inProgress"}">${codexCliHeaderRow(codexCliMarker(completed ? "completed" : "running"), `<strong class="codex-cli-label">${esc(displayAction)}</strong>${detail ? ` <span>${esc(detail)}</span>` : ""}`)}</div>`);
        } else if (item.type === "imageView" || item.type === "imageGeneration") {
          const label = item.type === "imageView" ? "Viewed image" : "Generated image";
          const detail = item.path || item.savedPath || item.prompt || item.result?.path || "";
          blocks.push(`<div class="codex-cli-entry codex-cli-image">${codexCliHeaderRow(codexCliMarker("completed"), `<strong class="codex-cli-label">${label}</strong>${detail ? ` <span>${esc(codexCliText(detail, 180))}</span>` : ""}`)}</div>`);
        } else if (item.type === "enteredReviewMode" || item.type === "exitedReviewMode") {
          const label = item.type === "enteredReviewMode" ? "Entered review mode" : "Exited review mode";
          const body = item.review ? `<div class="codex-cli-row-body"><div class="markdown-body">${renderMarkdown(String(item.review), { visualizations: false })}</div></div>` : "";
          blocks.push(`<div class="codex-cli-entry codex-cli-review">${codexCliHeaderRow(codexCliMarker("completed"), `<strong class="codex-cli-label">${label}</strong>`)}${item.review ? codexCliBranchRow(body) : ""}</div>`);
        } else if (item.type === "mcpToolCall" || item.type === "dynamicToolCall") {
          const server = String(item.server || "").replace(/^mcp__/, "").replace(/__.+$/, "");
          const namespace = String(item.namespace || "").replace(/__/g, ".").replace(/^\.+|\.+$/g, "");
          const tool = String(item.tool || "tool");
          const name = item.type === "mcpToolCall"
            ? `${server || "mcp"}.${tool}`
            : (namespace ? `${namespace}.${tool}` : tool);
          const status = transcriptStatus(item);
          const error = status === "failed" || status === "declined"
            ? (item.error?.message || (status === "declined" ? "Interrupted" : "Tool call failed"))
            : "";
          const output = error
            ? `Error: ${error}`
            : (extractMcpResultText(item.result) || String(item._progress || ""));
          blocks.push(codexCliToolEntry({
            kind: "mcp",
            name,
            args: item.arguments !== undefined ? codexCliCompactJson(item.arguments) : "",
            status,
            output,
            error,
            limit: 6,
          }));
        } else if (item.type === "collabAgentToolCall" || item.type === "subAgentActivity" || item.type === "hookRun") {
          const name = String(item.server || item.tool || item.name || item.type);
          const output = transcriptItemRawText(item.result || item.run || item) || String(item.output || "");
          blocks.push(codexCliToolEntry({ kind: "activity", name, args: item.arguments !== undefined ? codexCliCompactJson(item.arguments) : "", status: transcriptStatus(item), output, limit: 6 }));
        } else if (item.type === "sleep") {
          blocks.push(`<div class="codex-cli-entry codex-cli-sleep">${codexCliHeaderRow(codexCliMarker("running"), '<span class="codex-cli-dim">Waiting</span>')}</div>`);
        } else if (item.type === "notice") {
          blocks.push(codexCliNoticeEntry(item.message || transcriptItemRawText(item), item.level));
        } else if (item.type === "functionCallOutput") {
          const delegated = item.kind === "delegation" || ["create_thread", "send_message_to_thread"].includes(String(item.name || ""));
          if (delegated) {
            const output = typeof item.output === "string" ? item.output : (item.output?.text || "");
            const task = /<source_thread_id>([\s\S]*?)<\/source_thread_id>/.exec(output)?.[1]?.trim();
            blocks.push(`<div class="codex-cli-entry codex-cli-activity">${codexCliHeaderRow(codexCliMarker("completed"), `<strong class="codex-cli-label">Sent by Codex</strong>${task ? ` <span class="codex-cli-dim">from task ${esc(task)}</span>` : ""}`)}</div>`);
          }
        }
      }
    } else {
      for (const message of (Array.isArray(messages) ? messages : [])) {
        if (message.role === "user") {
          blocks.push(codexCliMessageEntry(String(message.text || ""), { role: "user" }));
        } else if (message.role === "assistant") {
          blocks.push(codexCliMessageEntry(String(message.text || ""), {
            role: "assistant",
            className: message.isStreaming ? "streaming" : "",
          }));
        }
      }
    }
    if (busy) {
      const elapsed = runtime?.turnStartedAtMs ? Date.now() - Number(runtime.turnStartedAtMs) : 0;
      blocks.push(`<div class="codex-cli-working"><span class="codex-cli-activity" aria-hidden="true">•</span><span><strong>Working</strong> <span class="codex-cli-dim">(${esc(codexCliElapsed(elapsed))} • esc to interrupt)</span></span></div>`);
    }
    return `<div class="terminal-transcript codex-cli-terminal">${blocks.join("") || '<div class="messages-empty">当前会话还没有消息</div>'}</div>`;
  }

  function renderLegacyConversation() {
    const thread = state.selectedThread;
    const busy = state.connection.isBusy;
    const runtime = runtimeFor(thread.id);
    const ready = state.connection.isActiveThreadReady;
    const loading = state.connection.isLoadingThread;
    const statusText = busy ? "执行中" : (ready ? "本地会话" : (loading ? "加载中" : "未激活"));
    const statusClass = busy ? "orange" : (ready ? "green" : "");
    const messages = state.messages || [];
    const transcript = Array.isArray(state.transcript) ? state.transcript : [];
    const terminalMode = conversationRenderMode === "terminal";

    let body = "";
    if (loading) {
      body = renderMessageSkeletonRows();
    } else if (!transcript.length && !messages.length && !busy) {
      body = `
        <div class="messages-empty">
          ${icons.chat}
          <span>${ready ? "当前会话还没有消息" : "正在准备本地会话..."}</span>
        </div>
      `;
    } else if (terminalMode) {
      body = renderTerminalConversation(transcript, messages, busy, runtime);
    } else if (transcript.length) {
      body = renderTranscript(transcript);
      if (busy) {
        body += `<div class="thinking-row"><span class="spinner mini-spinner"></span><span>${esc(runtime?.statusText || "正在处理")}...</span></div>`;
      }
    } else {
      body = messages.map((message) => {
        const roleClass = message.role === "user" ? "user" : "assistant";
        const copyId = message.role === "assistant" ? registerCopyText(message.text || "") : "";
        return `
          <div class="message-row ${roleClass} transcript-message">
            <div class="message-bubble">
              ${copyId ? `<div class="assistant-message-actions"><button class="message-copy-btn" data-action="copyText" data-copy-id="${escAttr(copyId)}" title="复制回复">${icons.copy}</button></div>` : ""}
              <div class="markdown-body">${renderMarkdown(message.text || "", { visualizations: message.role === "assistant" })}</div>
            </div>
          </div>
        `;
      }).join("");
      if (busy) {
        body += `<div class="thinking-row"><span class="spinner mini-spinner"></span><span>${esc(runtime?.statusText || "正在处理")}...</span></div>`;
      }
    }

    return `
      <section class="conversation-view">
        <header class="conversation-header">
          <div class="conversation-header-top">
            <button class="conversation-title-button" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" data-header="1" title="会话操作">
              <span class="conversation-title">${esc(sessionTitle(thread))}</span>
              ${icons.chevronDown}
            </button>
            <span class="conversation-header-spacer"></span>
            ${busy ? `<button class="conversation-header-action danger" data-action="interruptTurn" data-thread-id="${escAttr(thread.id)}" title="停止任务">${icons.x}<span>停止</span></button>` : ""}
            <div class="render-mode-toggle" role="group" aria-label="会话可视化输出模式">
              <button class="${terminalMode ? "" : "active"}" data-action="setRenderMode" data-mode="artifact" title="Artifact / File-based Visualization" aria-pressed="${terminalMode ? "false" : "true"}">${icons.file}<span>产物式可视化</span></button>
              <button class="${terminalMode ? "active" : ""}" data-action="setRenderMode" data-mode="terminal" title="Terminal Rendering" aria-pressed="${terminalMode ? "true" : "false"}">${icons.terminal}<span>终端渲染</span></button>
            </div>
            <button class="conversation-header-action ${summaryPanelOpen ? "active" : ""}" data-action="toggleSummaryPanel" title="${summaryPanelOpen ? "收起摘要" : "展开摘要"}" aria-label="${summaryPanelOpen ? "收起摘要" : "展开摘要"}">${icons.panelRight}</button>
            <button class="conversation-header-action" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" data-header="1" title="会话操作">${icons.more}</button>
          </div>
        </header>
        <div class="conversation-body">
          <div class="conversation-main">
            <div class="messages-scroll">
              <div class="messages-inner transcript-mode ${terminalMode ? "terminal-mode" : "artifact-mode"}">${body}</div>
            </div>
            <div class="conversation-composer">${loading ? renderComposerSkeleton(false) : renderComposer(true)}</div>
          </div>
          ${renderRightPanel(runtime, thread)}
        </div>
      </section>
    `;
  }

  function renderTaskPanel(runtime, thread) {
    if (state.connection.isLoadingThread) return renderTaskPanelSkeleton();
    const usage = runtime?.tokenUsage || {};
    const remaining = Math.max(0, Math.min(100, Number(usage.remainingPercent ?? 100)));
    const contextTokens = Number(usage.contextTokens || 0);
    const contextWindow = Number(usage.modelContextWindow || 0);
    const planSteps = runtime?.planSteps || [];
    const nodes = runtime?.taskNodes || [];
    const running = Boolean(runtime?.isRunning);
    const compacting = Boolean(runtime?.isCompacting);
    const nodeHtml = nodes.map((node) => `
      <div class="task-node status-${escAttr(node.status || "pending")}">
        <div class="task-node-rail"><span class="task-node-dot"></span><span class="task-node-line"></span></div>
        <div class="task-node-content">
          <div class="task-node-head">
            <span class="task-node-kind">${esc(String(node.kind || "task").toUpperCase())}</span>
            <span class="task-node-status">${esc(taskStatusLabel(node.status))}</span>
          </div>
          <div class="task-node-title">${esc(node.title || "任务节点")}</div>
          ${node.detail ? `<pre class="task-node-detail">${esc(node.detail)}</pre>` : ""}
          ${node.exitCode !== null && node.exitCode !== undefined ? `<div class="task-node-meta">exit ${esc(node.exitCode)}</div>` : ""}
        </div>
      </div>
    `).join("");
    const planHtml = planSteps.map((step) => `
      <div class="plan-node status-${escAttr(step.status || "pending")}">
        <span class="plan-node-icon">${step.status === "completed" ? "✓" : (step.status === "inProgress" ? "●" : "○")}</span>
        <span class="plan-node-text">${esc(step.step)}</span>
      </div>
    `).join("");

    return `
      <aside class="task-panel">
        <div class="task-panel-header">
          <div>
            <div class="task-panel-title">任务节点</div>
            <div class="task-panel-sub">${esc(runtime?.statusText || (running ? "执行中" : "暂无运行任务"))}</div>
          </div>
          ${running ? `<button class="ghost-btn danger tiny" data-action="interruptTurn" data-thread-id="${escAttr(thread.id)}">停止</button>` : ""}
        </div>
        <div class="context-card">
          <div class="context-card-head">
            <span>会话上下文</span>
            <strong>${esc(remaining)}% 剩余</strong>
          </div>
          <div class="context-bar"><span style="width:${remaining}%"></span></div>
          <div class="context-meta">
            ${contextWindow ? `${esc(formatTokenCount(contextTokens))} / ${esc(formatTokenCount(contextWindow))} tokens` : "等待 Codex 返回上下文窗口"}
          </div>
          <div class="context-meta">累计 ${esc(formatTokenCount(usage.totalTokens || 0))} tokens · 输出 ${esc(formatTokenCount(usage.outputTokens || 0))}</div>
          <button class="context-compact-btn" data-action="compactThread" data-thread-id="${escAttr(thread.id)}" ${compacting || state.connection.isBusy || !state.connection.isActiveThreadReady ? "disabled" : ""}>
            ${compacting ? '<span class="spinner mini-spinner"></span>正在压缩上下文' : "压缩会话上下文"}
          </button>
        </div>
        ${planSteps.length ? `
          <div class="task-section-title">执行计划</div>
          <div class="plan-list">${planHtml}</div>
        ` : ""}
        <div class="task-section-title">
          <span>执行节点</span>
          <span class="task-node-count">${nodes.length}</span>
        </div>
        <div class="task-timeline">
          ${nodeHtml || '<div class="task-panel-empty">发送任务后，命令、文件修改、MCP、联网搜索、子智能体和上下文压缩会按原生事件显示为垂直节点。</div>'}
        </div>
        ${runtime?.lastError ? `<div class="task-panel-error">${esc(runtime.lastError)}</div>` : ""}
      </aside>
    `;
  }

  function renderVoice() {
    const root = $("#voice-root");
    if (!root) return;
    if (!state.voice.isPresented) {
      if (root.childNodes.length) root.innerHTML = "";
      return;
    }
    const voice = state.voice;
    const phase = voice.phase || "idle";
    const isError = phase === "error";
    const isStopping = phase === "stopping";
    const voices = voice.voices || [];
    const selectedVoice = voice.selected || voices[0]?.voice || "";
    const phaseClass = `phase-${phase}`;
    const selectedOption = voices.find((item) => item.voice === selectedVoice);
    const voiceNote = selectedOption?.description || selectedOption?.accent || "";
    root.innerHTML = `
      <div class="voice-backdrop">
        <section class="voice-panel ${phaseClass}">
          <header class="voice-header">
            <div class="voice-brand">${icons.brand}<span>ChatGPT 语音</span></div>
            <div class="voice-header-actions">
              ${voices.length ? `
                <label class="voice-select-wrap">
                  <span class="sr-only">选择声音</span>
                  <select id="voice-select" class="voice-select" ${isError || isStopping ? "disabled" : ""}>
                    ${voices.map((item) => `<option value="${escAttr(item.voice)}" ${item.voice === selectedVoice ? "selected" : ""}>${esc(item.name)}</option>`).join("")}
                  </select>
                </label>
              ` : ""}
              <button class="icon-btn" data-action="refreshVoiceSettings" title="刷新语音设置">${icons.refresh}</button>
              <button class="icon-btn" data-action="stopVoice" title="结束语音对话">${icons.x}</button>
            </div>
          </header>
          <div class="voice-stage">
            <div class="voice-orb">
              <span class="voice-orb-ring ring-one"></span>
              <span class="voice-orb-ring ring-two"></span>
              <span class="voice-orb-core"></span>
            </div>
            <div class="voice-status">${esc(isError ? (voice.error || "语音对话失败") : (voice.statusText || "正在连接实时语音..."))}</div>
            ${voiceNote ? `<div class="voice-note">${esc(voiceNote)}</div>` : ""}
            <div class="voice-transcript-panel">
              ${voice.userTranscript ? `<div class="voice-transcript user"><span>你</span><p>${esc(voice.userTranscript)}</p></div>` : ""}
              ${voice.assistantTranscript ? `<div class="voice-transcript assistant"><span>ChatGPT</span><p>${esc(voice.assistantTranscript)}</p></div>` : ""}
              ${!voice.userTranscript && !voice.assistantTranscript ? '<div class="voice-transcript-empty">开始说话后，实时字幕会显示在这里。</div>' : ""}
            </div>
          </div>
          <footer class="voice-controls">
            <button class="voice-control-btn ${voiceMuted ? "muted" : ""}" data-action="toggleVoiceMute" ${isError || isStopping ? "disabled" : ""}>
              ${icons.mic}<span>${voiceMuted ? "取消静音" : "静音"}</span>
            </button>
            <button class="voice-control-btn primary-danger" data-action="stopVoice" ${isStopping ? "disabled" : ""}>
              <span class="voice-stop-square"></span><span>${isStopping ? "正在结束..." : "结束"}</span>
            </button>
          </footer>
        </section>
      </div>
    `;
  }

  function slashCommandAvailable(command) {
    const authenticated = Boolean(state.auth.isAuthenticated);
    const hasThread = Boolean(state.selectedThreadID || state.selectedThread);
    const activeReady = Boolean(state.connection.isActiveThreadReady);
    const busy = Boolean(state.connection.isBusy);
    switch (command.name) {
      case "new": return true;
      case "model": return authenticated && (state.models || []).length > 0;
      case "permissions": return authenticated && (state.permission.modes || []).length > 0;
      case "compact": return hasThread && activeReady && !busy;
      case "review": return hasThread && activeReady && !busy;
      case "rename":
      case "fork":
      case "archive":
      case "delete":
      case "copy":
      case "status": return hasThread;
      case "skills":
      case "plugins":
      case "mcp":
      case "import":
      case "hooks":
      case "usage": return authenticated;
      case "pwd": return hasThread || Boolean(state.connection.defaultWorkingDirectory);
      default: return true;
    }
  }

  function slashCommandDescription(command) {
    const runtime = state.selectedThreadID ? runtimeFor(state.selectedThreadID) : null;
    switch (command.name) {
      case "model": return `当前：${state.connection.selectedModelDisplayName || "未选择"} · ${reasoningLabel(state.connection.selectedReasoningEffort) || "默认等级"}`;
      case "permissions": return `当前：${state.permission.label || "请求批准"} · 切换权限级别`;
      case "compact": return `剩余上下文 ${Number(runtime?.tokenUsage?.remainingPercent ?? 100)}% · 压缩当前会话`;
      case "usage": return state.rateLimit?.available ? `当前每周剩余 ${Number(state.rateLimit.remainingPercent || 0)}%` : "读取 ChatGPT 套餐额度";
      case "pwd": return state.selectedThread?.cwd || state.connection.defaultWorkingDirectory || command.description;
      case "skills": return `当前可用 ${(state.capabilities?.skills || []).filter((item) => item.enabled).length} 个 Skills`;
      case "plugins": return `当前已加载 ${(state.capabilities?.plugins || []).filter((item) => item.installed && item.enabled).length} 个插件`;
      case "mcp": return `当前 ${(state.capabilities?.mcpServers || []).length} 个 MCP Server`;
      case "archive":
      case "delete":
      case "rename":
      case "fork":
      case "copy":
      case "status": return state.selectedThread ? command.description : "打开会话后可用";
      default: return command.description;
    }
  }

  function isSlashMenuActive() {
    return !slashMenuDismissed && composerDraft.startsWith("/") && !composerDraft.includes("\n") && !/\s/.test(composerDraft.slice(1));
  }

  function currentSlashItems() {
    if (!isSlashMenuActive()) return [];
    const query = composerDraft.slice(1).toLowerCase();
    return SLASH_COMMANDS.filter((command) => slashCommandAvailable(command)).filter((command) => {
      if (!query) return true;
      const haystack = [command.name, command.label, slashCommandDescription(command), ...(command.aliases || [])].join(" ").toLowerCase();
      return haystack.includes(query);
    }).slice(0, 14);
  }

  function slashMenuHtml() {
    if (!isSlashMenuActive()) return "";
    const items = currentSlashItems();
    if (!items.length) {
      return '<div class="slash-menu"><div class="slash-menu-caption">Codex 命令</div><div class="slash-menu-empty">当前上下文没有匹配的命令</div></div>';
    }
    slashSelectionIndex = Math.max(0, Math.min(items.length - 1, slashSelectionIndex));
    return `
      <div class="slash-menu" role="listbox" aria-label="Codex 命令">
        <div class="slash-menu-caption">${composerDraft.length > 1 ? "匹配当前上下文的命令" : "Codex 命令"}</div>
        ${items.map((command, index) => `
          <button class="slash-command-item ${index === slashSelectionIndex ? "selected" : ""}" data-action="selectSlashCommand" data-name="${escAttr(command.name)}" role="option">
            <code>${esc(command.usage)}</code>
            <span>${esc(slashCommandDescription(command))}</span>
          </button>
        `).join("")}
      </div>
    `;
  }

  function findMentionContext(value, caret = null) {
    const text = String(value || "");
    const end = Number.isInteger(caret) ? Math.max(0, Math.min(text.length, caret)) : text.length;
    const before = text.slice(0, end);
    const match = /(?:^|[\s(])@([^\s@]*)$/.exec(before);
    if (!match) return null;
    const query = match[1] || "";
    return { query, start: end - query.length - 1, end };
  }

  function mentionMatches(query, values) {
    const normalizedQuery = String(query || "").toLowerCase().replace(/^@/, "");
    if (!normalizedQuery) return true;
    const haystack = values.join(" ").toLowerCase();
    if (haystack.includes(normalizedQuery)) return true;
    let cursor = 0;
    for (const char of normalizedQuery.replace(/\s+/g, "")) {
      const found = haystack.indexOf(char, cursor);
      if (found < 0) return false;
      cursor = found + 1;
    }
    return true;
  }

  function currentMentionItems() {
    if (mentionMenuDismissed || !mentionContext) return [];
    const query = mentionContext.query || "";
    const items = [];
    const seen = new Set();
    const push = (item) => {
      const key = `${item.type}:${item.insertText}`;
      if (seen.has(key) || items.length >= 30) return;
      seen.add(key);
      items.push(item);
    };
    for (const file of (state.mentionFiles || [])) {
      const relPath = String(file.path || file.fileName || "");
      if (!relPath || !mentionMatches(query, [file.fileName || "", relPath])) continue;
      push({
        type: "file",
        group: file.matchType === "directory" ? "文件夹" : "文件",
        label: file.fileName || relPath.split("/").pop() || relPath,
        detail: relPath,
        insertText: `@${relPath}`,
        icon: file.matchType === "directory" ? "folder" : "file",
      });
    }
    for (const project of (state.projects || [])) {
      if (!mentionMatches(query, [project.name, ...(project.roots || [])])) continue;
      push({
        type: "project",
        group: "项目",
        label: project.name,
        detail: project.primaryRoot || (project.roots || []).join(" · "),
        insertText: `@${project.name}`,
        icon: "folder",
      });
    }
    for (const skill of (state.capabilities?.skills || []).filter((item) => item.enabled)) {
      if (!mentionMatches(query, [skill.name, skill.description || ""])) continue;
      push({
        type: "skill",
        group: "Skills",
        label: skill.name,
        detail: skill.description || skill.scope || "Skill",
        insertText: `@${skill.name}`,
        icon: "sparkle",
      });
    }
    for (const plugin of (state.capabilities?.plugins || []).filter((item) => item.installed && item.enabled)) {
      if (!mentionMatches(query, [plugin.name, plugin.marketplace || ""])) continue;
      push({
        type: "plugin",
        group: "插件",
        label: plugin.name,
        detail: plugin.marketplace || "Plugin",
        insertText: `@${plugin.name}`,
        icon: "plugin",
      });
    }
    for (const app of (state.capabilities?.apps || []).filter((item) => item.enabled && item.accessible)) {
      if (!mentionMatches(query, [app.name, app.description || ""])) continue;
      push({
        type: "app",
        group: "连接器",
        label: app.name,
        detail: app.description || "App",
        insertText: `@${app.name}`,
        icon: "cloud",
      });
    }
    return items;
  }

  let mentionItemsCache = [];

  function isMentionMenuActive() {
    return Boolean(mentionContext && !mentionMenuDismissed && !isSlashMenuActive());
  }

  function mentionMenuHtml() {
    if (!isMentionMenuActive()) return "";
    const items = currentMentionItems();
    mentionItemsCache = items;
    if (!items.length) {
      return `<div class="slash-menu mention-menu" role="listbox" aria-label="提及">
        <div class="slash-menu-caption">@ 提及当前上下文</div>
        <div class="slash-menu-empty">${state.isSearchingMentionFiles ? "正在搜索当前工作区文件…" : "当前工作区没有匹配项"}</div>
      </div>`;
    }
    mentionSelectionIndex = Math.max(0, Math.min(items.length - 1, mentionSelectionIndex));
    let currentGroup = "";
    const rows = items.map((item, index) => {
      const groupHeader = item.group !== currentGroup
        ? `<div class="mention-group-caption">${esc(item.group)}</div>`
        : "";
      currentGroup = item.group;
      return `${groupHeader}
        <button class="slash-command-item mention-item ${index === mentionSelectionIndex ? "selected" : ""}" data-action="selectMentionItem" data-index="${index}" role="option">
          <span class="mention-item-icon">${icons[item.icon] || icons.file}</span>
          <span class="mention-item-copy"><code>${esc(item.insertText)}</code><small>${esc(item.detail)}</small></span>
        </button>`;
    }).join("");
    return `
      <div class="slash-menu mention-menu" role="listbox" aria-label="提及当前上下文">
        <div class="slash-menu-caption">${state.isSearchingMentionFiles ? "正在搜索文件并合并上下文…" : "提及当前上下文"}</div>
        <div class="mention-items">${rows}</div>
      </div>
    `;
  }

  function shortcutMenuHtml() {
    return isSlashMenuActive() ? slashMenuHtml() : mentionMenuHtml();
  }

  function updateSlashMenu() {
    const root = $("#slash-menu-root");
    if (root) root.innerHTML = shortcutMenuHtml();
  }

  function applyMentionItem(item) {
    if (!item) return;
    const input = $("#composer-input");
    const value = input ? input.value : composerDraft;
    const caret = input && Number.isInteger(input.selectionStart) ? input.selectionStart : value.length;
    const context = findMentionContext(value, caret) || mentionContext;
    if (!context) return;
    const replacement = `${item.insertText} `;
    composerDraft = `${value.slice(0, context.start)}${replacement}${value.slice(context.end)}`;
    mentionMenuDismissed = true;
    mentionContext = null;
    if (input) {
      input.value = composerDraft;
      const nextCaret = context.start + replacement.length;
      input.focus();
      try { input.setSelectionRange(nextCaret, nextCaret); } catch (_) {}
      autoResize(input);
    }
    updateSlashMenu();
  }

  function scheduleMentionSearch(context) {
    if (!context) return;
    const query = context.query || "";
    if (query === mentionSearchQuery) return;
    mentionSearchQuery = query;
    clearTimeout(mentionSearchTimer);
    mentionSearchTimer = setTimeout(() => {
      send("searchMentionFiles", { query });
    }, query ? 110 : 0);
  }

  function clearComposerDraft() {
    composerDraft = "";
    composerAttachments = [];
    slashMenuDismissed = false;
    mentionMenuDismissed = false;
    mentionContext = null;
    mentionSearchQuery = null;
    mentionSelectionIndex = 0;
    slashSelectionIndex = 0;
    const input = $("#composer-input");
    if (input) {
      input.value = "";
      autoResize(input);
    }
    updateSlashMenu();
  }

  function lastAssistantText() {
    const transcript = Array.isArray(state.transcript) ? state.transcript : [];
    for (let index = transcript.length - 1; index >= 0; index -= 1) {
      const item = transcript[index];
      if (item?.type === "agentMessage" && String(item.text || "").trim()) return String(item.text);
    }
    const messages = state.messages || [];
    for (let index = messages.length - 1; index >= 0; index -= 1) {
      if (messages[index]?.role === "assistant" && String(messages[index].text || "").trim()) {
        return String(messages[index].text);
      }
    }
    return "";
  }

  function executeSlashCommand(rawText) {
    const raw = String(rawText || "").trim();
    if (!raw.startsWith("/")) return false;
    const pieces = raw.slice(1).trim().split(/\s+/);
    const name = (pieces.shift() || "").toLowerCase();
    const args = pieces.join(" ").trim();
    const command = SLASH_COMMANDS.find((candidate) =>
      candidate.name === name || (candidate.aliases || []).includes(name)
    );
    if (!command) {
      toast(`未知命令：/${name}`, "error");
      return true;
    }
    if (!slashCommandAvailable(command)) {
      toast(`当前上下文不可用：/${command.name}`, "error");
      return true;
    }
    const selected = state.selectedThread;
    const threadId = selected?.id || state.selectedThreadID || "";
    const clearAfter = () => clearComposerDraft();

    switch (command.name) {
      case "new":
        clearAfter();
        send("newChat");
        break;
      case "model":
        clearAfter();
        document.querySelector('[data-action="openModelDial"]')?.click();
        break;
      case "permissions":
        clearAfter();
        document.querySelector('[data-action="openPermissionMenu"]')?.click();
        break;
      case "compact":
        if (!threadId) { toast("请先打开一个会话", "error"); break; }
        clearAfter();
        send("compactThread", { threadId });
        break;
      case "review":
        if (!state.connection.isActiveThreadReady || state.connection.isBusy) {
          toast("请先打开并激活一个空闲会话", "error");
          break;
        }
        clearAfter();
        send("startReview", { target: { type: "uncommittedChanges" }, label: "审查未提交更改" });
        break;
      case "rename":
        if (!selected) { toast("请先打开一个会话", "error"); break; }
        if (args) {
          clearAfter();
          send("renameThread", { threadId: selected.id, name: args });
        } else {
          clearAfter();
          renameThreadId = selected.id;
          renameThreadName = selected.title || "";
          localModal = "renameThread";
          renderModal();
          requestAnimationFrame(() => document.querySelector("#thread-rename-input")?.focus());
        }
        break;
      case "fork":
        if (!selected) { toast("请先打开一个会话", "error"); break; }
        clearAfter();
        send("forkThread", { threadId: selected.id });
        break;
      case "archive":
        if (!threadId) { toast("请先打开一个会话", "error"); break; }
        clearAfter();
        send("archiveThread", { threadId });
        break;
      case "delete":
        if (!selected) { toast("请先打开一个会话", "error"); break; }
        clearAfter();
        deleteThreadId = selected.id;
        localModal = "deleteThread";
        renderModal();
        break;
      case "copy": {
        const text = lastAssistantText();
        clearAfter();
        if (!text) {
          toast("当前会话还没有可复制的助手回复", "error");
          break;
        }
        send("copyText", { text });
        toast("已复制最后一条回复", "ok");
        break;
      }
      case "status": {
        clearAfter();
        const runtime = threadId ? runtimeFor(threadId) : null;
        const remainingContext = Number(runtime?.tokenUsage?.remainingPercent ?? 100);
        const weekly = state.rateLimit?.available
          ? `剩余 ${Number(state.rateLimit.remainingPercent || 0)}%`
          : "暂不可用";
        const lines = [
          `模型：${state.connection.selectedModelDisplayName || "未选择"}`,
          `推理等级：${reasoningLabel(state.connection.selectedReasoningEffort) || "默认"}`,
          `权限：${state.permission.label || "请求批准"}`,
          `上下文：剩余 ${remainingContext}%`,
          `每周额度：${weekly}`,
          `目录：${selected?.cwd || state.connection.defaultWorkingDirectory || "未设置"}`,
        ];
        toast(lines.join("\n"), "ok");
        break;
      }
      case "skills":
        clearAfter();
        capTab = 0;
        send("showCapabilities");
        break;
      case "plugins":
        clearAfter();
        capTab = 1;
        send("showCapabilities");
        break;
      case "mcp":
        clearAfter();
        capTab = 2;
        send("showCapabilities");
        break;
      case "import":
        clearAfter();
        configDraftInstructions = null;
        localModal = "more";
        settingsPage = "import";
        renderModal();
        if (!(state.externalAgent?.items || []).length) send("detectExternalAgentConfig");
        break;
      case "hooks":
        clearAfter();
        configDraftInstructions = null;
        localModal = "more";
        settingsPage = "hooks";
        send("refreshHooks");
        renderModal();
        break;
      case "pwd":
        clearAfter();
        toast(selected?.cwd || state.connection.defaultWorkingDirectory || "未设置工作目录", "ok");
        break;
      case "usage":
        clearAfter();
        quotaLocked = true;
        renderSidebar();
        send("refreshRateLimits");
        break;
      default:
        clearAfter();
        break;
    }
    return true;
  }

  function renderQueuedMessages() {
    const threadID = state.selectedThreadID;
    if (!threadID) return "";
    const runtime = runtimeFor(threadID);
    const queued = runtime?.queuedMessages || [];
    if (!queued.length) return "";
    const running = Boolean(runtime?.isRunning);
    return `
      <div class="queued-message-strip" aria-label="排队消息">
        <div class="queued-message-caption">排队消息 · ${queued.length}</div>
        ${queued.map((message) => `
          <div class="queued-message-row">
            <span class="queued-message-glyph">↳</span>
            <span class="queued-message-text" title="${escAttr(message.text || "")}">${esc(message.text || "附件消息")}</span>
            ${!running ? `<button class="queued-message-action" data-action="startQueuedMessage" data-thread-id="${escAttr(threadID)}" data-queued-id="${escAttr(message.id)}" title="立即发送">▶</button>` : ""}
            <button class="queued-message-action" data-action="removeQueuedMessage" data-thread-id="${escAttr(threadID)}" data-queued-id="${escAttr(message.id)}" title="移除排队消息">${icons.x}</button>
          </div>
        `).join("")}
      </div>
    `;
  }

  function renderLegacyComposer(isConversation) {
    const showEnvironmentBar = !isConversation;
    const ready = state.connection.isActiveThreadReady;
    const busy = state.connection.isBusy;
    const disabled = isConversation && !ready;
    const selectedProject = (state.projects || []).find((p) => p.id === state.selectedProjectID)
      || (state.projects || []).find((p) => p.id === state.selectedThread?.projectId);
    const projectName = selectedProject?.name || "本地工作区";
    const speedLabel = activeModelSpeedLabel();
    const permissionLabel = state.permission.label || "请求批准";
    const voicePresented = Boolean(state.voice.isPresented);
    const placeholder = disabled
      ? "正在准备本地会话..."
      : (busy ? "继续输入并加入队列..." : "随心输入");
    const hasComposerContent = Boolean(composerDraft.trim() || composerAttachments.length);
    const primaryDisabled = disabled && hasComposerContent;
    const attachmentHtml = composerAttachments.length ? `
      <div class="composer-attachments">
        ${composerAttachments.map((item, index) => `
          <div class="attachment-chip">
            <span class="attachment-kind">${item.kind === "image" ? "图" : (item.kind === "audio" ? "音" : "文")}</span>
            <span class="attachment-name" title="${escAttr(item.path)}">${esc(item.name)}</span>
            <button data-action="removeAttachment" data-index="${index}" title="移除附件">${icons.x}</button>
          </div>
        `).join("")}
      </div>
    ` : "";
    return `
      <div class="composer-stack ${showEnvironmentBar ? "new-chat-composer" : "conversation-composer-stack"}">
        <div id="slash-menu-root">${shortcutMenuHtml()}</div>
        ${renderQueuedMessages()}
        ${showEnvironmentBar ? `
          <div class="environment-bar codex-environment-bar new-chat-environment-bar">
            <button class="env-btn env-location-btn ${envMenu?.kind === "location" ? "active" : ""}" data-action="openEnvMenu" data-env-menu="location" title="位置 ⌥⌘E" aria-haspopup="menu" aria-expanded="${envMenu?.kind === "location" ? "true" : "false"}">
              ${icons.computer}<span>此计算机</span>
              <span class="env-location-tooltip" role="tooltip"><span>位置</span><kbd>⌥⌘E</kbd></span>
            </button>
            <button class="env-btn env-project-btn ${selectedProject ? "has-project" : ""} ${envMenu?.kind === "project" ? "active" : ""}" data-action="openEnvMenu" data-env-menu="project" title="选择项目" aria-haspopup="menu" aria-expanded="${envMenu?.kind === "project" ? "true" : "false"}">
              ${icons.folder}<span>${esc(selectedProject ? projectName : "不在项目中工作")}</span>
            </button>
          </div>
        ` : ""}
        <div class="composer-shell">
          <div class="composer-card">
            ${attachmentHtml}
            <textarea id="composer-input" class="composer-input" placeholder="${escAttr(placeholder)}" ${disabled ? "disabled" : ""}></textarea>
            <div class="composer-actions">
              <div class="composer-left">
                <button class="composer-icon-btn" data-action="chooseAttachments" title="添加附件">${icons.plus}</button>
                <button class="permission-btn mode-${escAttr(state.permission.mode || "ask")}" data-action="openPermissionMenu" title="${escAttr(state.permission.description || "权限模式")}"><span>${esc(permissionLabel)}</span></button>
              </div>
              <div class="composer-right">
                <button class="model-speed-pill" data-action="openModelDial" aria-label="选择推理强度">
                  <span class="model-speed-text">${esc(speedLabel)}</span>
                  <span class="model-speed-tooltip">选择推理强度 <kbd>⌃⇧M</kbd></span>
                </button>
                <button class="composer-icon-btn dictation-btn ${dictationActive ? "active" : ""}" data-action="toggleDictation" title="${dictationActive ? "停止语音输入" : "语音输入"}">${icons.mic}</button>
                ${hasComposerContent
                  ? `<button class="send-btn" data-action="sendPrompt" title="${busy ? "加入队列" : "发送"}" ${primaryDisabled ? "disabled" : ""}>${icons.send}</button>`
                  : `<button class="send-btn voice-primary-btn ${voicePresented ? "active" : ""}" data-action="toggleVoice" title="${voicePresented ? "结束语音对话" : "开始语音对话"}" ${isConversation && (!ready || busy) ? "disabled" : ""}>${voicePresented ? '<span class="voice-stop-square light"></span>' : icons.waveform}</button>`}
              </div>
            </div>
          </div>
        </div>
      </div>
    `;
  }

  function renderFullAccessConfirm() {
    return `
      <div class="modal-backdrop full-access-backdrop">
        <div class="full-access-modal" role="alertdialog" aria-modal="true" aria-labelledby="full-access-title">
          <div class="full-access-title-row">
            ${icons.alert}
            <h2 id="full-access-title">要开启完整访问权限吗？</h2>
          </div>
          <p class="full-access-lead">Codex 将能够在未经您许可的情况下，在这台计算机上的任何位置运行命令、使用互联网，以及创建和编辑文件。这包括但不限于：</p>
          <div class="full-access-capabilities">
            <div class="full-access-capability">
              <span class="full-access-icon blue">${icons.folder}</span>
              <div><strong>文件和文件夹</strong><p>读取、创建、修改、上传或删除此计算机上任意位置的文件</p></div>
            </div>
            <div class="full-access-capability">
              <span class="full-access-icon gray">${icons.terminal}</span>
              <div><strong>终端命令</strong><p>运行命令、安装软件和更改系统设置</p></div>
            </div>
            <div class="full-access-capability">
              <span class="full-access-icon cyan">${icons.cloud}</span>
              <div><strong>互联网和已连接的应用</strong><p>访问网站、发送数据并使用已启用的插件</p></div>
            </div>
          </div>
          <p class="full-access-warning">这会带来敏感数据丢失或泄露、提示注入等风险。你可以将其关闭。<button class="inline-link" data-action="openExternalURL" data-url="https://help.openai.com/">了解更多</button></p>
          <div class="full-access-actions">
            <button class="full-access-cancel" data-action="cancelFullAccessConfirm">取消</button>
            <button class="full-access-confirm" data-action="confirmFullAccess">${icons.alert}<span>确认</span></button>
          </div>
        </div>
      </div>
    `;
  }

  function renderModal() {
    const root = $("#modal-root");
    if (state.approvalPrompt) {
      root.innerHTML = `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header">
              ${icons.alert}
              <div class="modal-title">${esc(state.approvalPrompt.title || "操作授权")}</div>
            </div>
            <div class="modal-body">
              <div class="approval-details">${esc(state.approvalPrompt.details || "")}</div>
            </div>
            <div class="modal-footer">
              <button class="ghost-btn" data-action="resolveApproval" data-accept="false">拒绝</button>
              <button class="primary-btn" data-action="resolveApproval" data-accept="true">允许一次</button>
            </div>
          </div>
        </div>
      `;
      return;
    }
    if (permissionConfirmOpen) {
      root.innerHTML = renderFullAccessConfirm();
      return;
    }
    if (visualizationModal) {
      root.innerHTML = `
        <div class="modal-backdrop visualization-backdrop">
          <div class="visualization-modal" role="dialog" aria-modal="true" aria-label="${escAttr(visualizationModal.title || "可视化")}">
            <div class="visualization-modal-head">
              <div class="visualization-modal-copy">
                <div class="visualization-modal-title">${esc(visualizationModal.title || "可视化")}</div>
                <div class="visualization-modal-subtitle">${esc(visualizationModal.file || "")} · Codex 原生交互可视化</div>
              </div>
              <span style="flex:1"></span>
              <button class="ghost-btn" data-action="openVisualizationExternal">在浏览器中打开</button>
              <button class="icon-btn" data-action="closeVisualization" title="关闭">${icons.x}</button>
            </div>
            <div class="visualization-modal-body">
              <iframe id="visualization-frame" class="visualization-frame" sandbox="allow-scripts" referrerpolicy="no-referrer" title="${escAttr(visualizationModal.title || "可视化")}"></iframe>
            </div>
          </div>
        </div>
      `;
      const frame = root.querySelector("#visualization-frame");
      if (frame) frame.srcdoc = visualizationModal.html || "";
      return;
    }
    if (diffModal) {
      const files = diffModal.files || [];
      root.innerHTML = `
        <div class="modal-backdrop">
          <div class="diff-review-modal" role="dialog" aria-modal="true" aria-label="查看更改">
            <div class="diff-review-head">
              <div>
                <div class="diff-review-title">${files.length === 1 ? "编辑了 1 个文件" : `编辑了 ${files.length} 个文件`}</div>
                <div class="diff-review-subtitle">Codex 本轮文件变更</div>
              </div>
              <span style="flex:1"></span>
              <button class="icon-btn" data-action="closeDiffModal" title="关闭">${icons.x}</button>
            </div>
            <div class="diff-review-body">
              ${files.map(({ path, change }) => {
                const info = patchKindInfo(change?.kind);
                return `<section class="diff-review-file">
                  <div class="diff-review-file-head">
                    <span class="file-kind-badge kind-${escAttr(info.type)}">${esc(info.label)}</span>
                    <code>${esc(path)}</code>
                  </div>
                  <pre class="diff-pre">${change?.diff ? renderDiffText(change.diff) : '<span class="diff-line diff-empty">（无差异内容）</span>'}</pre>
                </section>`;
              }).join("")}
              ${diffModal.patch ? `<pre class="diff-review-patch">${esc(diffModal.patch)}</pre>` : ""}
            </div>
          </div>
        </div>
      `;
      return;
    }
    if (projectModal) {
      root.innerHTML = renderProjectModal();
      return;
    }
    if (state.capabilities.isPresented) {
      root.innerHTML = renderCapabilitiesModal();
      return;
    }
    if (oauthBridgeEditor) {
      root.innerHTML = renderOAuthBridgeEditorModal();
      return;
    }
    if (oauthBridgeMappingEditor) {
      root.innerHTML = renderOAuthBridgeMappingModal();
      return;
    }
    if (localModal) {
      root.innerHTML = renderLocalModal();
      return;
    }
    if (root.childNodes.length) root.innerHTML = "";
  }

  function renderProjectModal() {
    const modal = projectModal;
    const isEdit = modal.mode === "edit";
    const roots = modal.roots || [];
    const title = isEdit ? "项目设置" : "创建项目";
    const submitLabel = isEdit ? "保存修改" : "创建项目";
    const canSubmit = Boolean(modal.name.trim() && roots.length);
    return `
      <div class="modal-backdrop project-modal-backdrop">
        <div class="modal-card project-create-card" role="dialog" aria-modal="true" aria-label="${escAttr(title)}">
          <div class="project-modal-header">
            <div class="project-modal-title">${esc(title)}</div>
            <button class="icon-btn" data-action="closeProjectModal" title="关闭">${icons.x}</button>
          </div>
          <div class="project-modal-body">
            <label class="project-name-field">
              ${icons.folder}
              <input id="project-name-input" type="text" maxlength="160" placeholder="项目名称" value="${escAttr(modal.name || "")}" autocomplete="off" />
            </label>
            <div class="project-source-label">源文件夹</div>
            <div class="source-folders-box ${roots.length ? "has-folders" : ""}">
              ${roots.length ? `
                <div class="selected-folder-list">
                  ${roots.map((path, index) => `
                    <div class="selected-folder-row ${index === 0 ? "primary" : ""}">
                      <span class="selected-folder-icon">${icons.folder}</span>
                      <div class="selected-folder-copy">
                        <div class="selected-folder-name">${esc(path.split("/").filter(Boolean).pop() || path)}</div>
                        <div class="selected-folder-path" title="${escAttr(path)}">${esc(path)}</div>
                      </div>
                      ${index === 0 ? '<span class="primary-folder-badge">主文件夹</span>' : `<button class="ghost-btn tiny" data-action="setProjectFolderPrimary" data-index="${index}">设为主文件夹</button>`}
                      <button class="icon-btn small" data-action="removeProjectFolder" data-index="${index}" title="移除文件夹">${icons.x}</button>
                    </div>
                  `).join("")}
                </div>
                <button class="add-folder-inline" data-action="chooseProjectFolders">${icons.folderPlus}<span>添加另一个文件夹</span></button>
              ` : `
                <div class="folder-prompt-row">
                  <span>在本机添加文件夹</span>
                  ${icons.chevronDown}
                </div>
                <button class="add-folder-btn" data-action="chooseProjectFolders">${icons.folderPlus}<span>添加</span></button>
              `}
            </div>
          </div>
          <div class="project-modal-footer">
            <button class="project-cancel-btn" data-action="closeProjectModal">取消</button>
            <button class="project-create-btn" data-action="submitProjectModal" ${canSubmit ? "" : "disabled"}>${esc(submitLabel)}</button>
          </div>
        </div>
      </div>
    `;
  }

  function renderCapabilitiesModal() {
    const capabilities = state.capabilities;
    const tabs = [
      { id: 0, label: `Skills (${capabilities.skills?.length || 0})` },
      { id: 1, label: `Plugins (${capabilities.plugins?.length || 0})` },
      { id: 2, label: `MCP (${capabilities.mcpServers?.length || 0})` },
      { id: 3, label: `Apps (${capabilities.apps?.length || 0})` },
    ];
    const tabItems = capTab === 0
      ? (capabilities.skills || [])
      : (capTab === 1 ? (capabilities.plugins || []) : (capTab === 2 ? (capabilities.mcpServers || []) : (capabilities.apps || [])));
    const forcedSkeleton = capabilitySkeletonTab === capTab && Date.now() < capabilitySkeletonUntil;
    const refreshingSkeleton = Boolean(capabilities.isRefreshing && !tabItems.length);
    const skeletonLoading = forcedSkeleton || refreshingSkeleton;
    let body = skeletonLoading ? renderCapabilitySkeleton() : "";
    if (!skeletonLoading && capTab === 0) {
      const skills = capabilities.skills || [];
      body = `
        <div class="form-row">
          <span class="cap-desc">来自专属 CODEX_HOME 与当前项目目录的 Skills</span>
          <button class="ghost-btn" data-action="openSkillsDirectory">打开 Skills 目录</button>
        </div>
        ${skills.length ? skills.map((skill) => `
          <div class="cap-card">
            <div class="cap-card-main">
              <div class="cap-title-row">
                <span class="cap-title">${esc(skill.name)}</span>
                <span class="chip">${esc(skill.scope)}</span>
                ${skill.pluginId ? `<span class="chip">${esc(skill.pluginId)}</span>` : ""}
              </div>
              ${skill.description ? `<div class="cap-desc">${esc(skill.description)}</div>` : ""}
              <div class="cap-path" title="${escAttr(skill.path)}">${esc(skill.path)}</div>
            </div>
            <button class="ghost-btn" data-action="toggleSkill" data-name="${escAttr(skill.name)}">${skill.enabled ? "停用" : "启用"}</button>
          </div>
        `).join("") : '<div class="empty-sidebar">暂无 Skills</div>'}
      `;
    } else if (!skeletonLoading && capTab === 1) {
      const plugins = capabilities.plugins || [];
      body = `
        <div class="form-row">
          <span class="cap-desc">当前客户端专属 CODEX_HOME 中的插件与 Marketplace</span>
          <button class="ghost-btn" data-action="reconcilePlugins">同步安装状态</button>
          <button class="ghost-btn" data-action="openPluginsDirectory">打开插件目录</button>
        </div>
        ${plugins.length ? plugins.map((plugin) => `
          <div class="cap-card">
            <div class="cap-card-main">
              <div class="cap-title-row">
                <span class="cap-title">${esc(plugin.name)}</span>
                <span class="chip">${plugin.installed ? "已安装" : "未安装"}</span>
                <span class="chip">${plugin.enabled ? "已启用" : "未启用"}</span>
              </div>
              <div class="cap-desc">${esc(plugin.marketplace)} · ${esc(plugin.sourceType)} ${esc(plugin.sourceValue || "")}</div>
            </div>
            ${plugin.installed
              ? `<div class="form-row"><button class="ghost-btn" data-action="togglePlugin" data-plugin-id="${escAttr(plugin.id || plugin.pluginID || "")}">${plugin.enabled ? "停用" : "启用"}</button><button class="ghost-btn danger" data-action="uninstallPlugin" data-plugin-id="${escAttr(plugin.id || plugin.pluginID || "")}">卸载</button></div>`
              : `<button class="primary-btn" data-action="installPluginDirect" data-plugin-name="${escAttr(plugin.name || plugin.pluginID || "")}">安装</button>`}
          </div>
        `).join("") : '<div class="empty-sidebar">暂无插件</div>'}
        <div class="section-title">安装插件</div>
        <div class="form-row">
          <input class="field" id="plugin-name" placeholder="插件名称" value="${escAttr(capDraft.pluginName)}" />
          <input class="field" id="plugin-marketplace" placeholder="Marketplace 本地路径（可选）" value="${escAttr(capDraft.pluginMarketplace)}" />
          <input class="field" id="plugin-remote" placeholder="远程 Marketplace 名称（可选）" value="${escAttr(capDraft.pluginRemote)}" />
          <button class="primary-btn" data-action="installPlugin">安装</button>
        </div>
        <div class="section-title">添加 Marketplace</div>
        <div class="form-row">
          <input class="field" id="marketplace-source" placeholder="Marketplace Git URL 或本地路径" value="${escAttr(capDraft.marketplaceSource)}" />
          <button class="ghost-btn" data-action="addMarketplace">添加 Marketplace</button>
        </div>
      `;
    } else if (!skeletonLoading && capTab === 2) {
      const servers = capabilities.mcpServers || [];
      body = `
        <div class="form-row">
          <span class="cap-desc">MCP Server 状态与专属配置</span>
          <button class="ghost-btn" data-action="reloadMCP">重新加载 MCP</button>
          <button class="ghost-btn" data-action="openMCPConfigFile">打开 MCP 配置文件</button>
        </div>
        ${servers.length ? servers.map((server) => `
          <div class="cap-card">
            <div class="cap-card-main">
              <div class="cap-title-row">
                <span class="cap-title">${esc(server.name)}</span>
                <span class="chip">${esc(server.runtimeStatus)}</span>
                <span class="chip">${esc(server.authStatus)}</span>
              </div>
              <div class="cap-desc">工具数：${server.toolCount || 0}</div>
              ${server.toolsError ? `<div class="cap-desc" style="color:#ff8a82">${esc(server.toolsError)}</div>` : ""}
            </div>
            ${server.runtimeStatus === "authenticationRequired" || server.authStatus === "notLoggedIn" ? `<button class="ghost-btn" data-action="mcpOAuthLogin" data-name="${escAttr(server.name)}">OAuth 登录</button>` : ""}
          </div>
        `).join("") : '<div class="empty-sidebar">暂无 MCP Server</div>'}
        <div class="section-title">添加 MCP Server</div>
        <div class="form-grid">
          <div class="form-row">
            <span class="field-label">名称</span>
            <input class="field" id="mcp-name" placeholder="my_mcp_server" value="${escAttr(capDraft.mcpName)}" />
            <span class="field-label">HTTP 地址</span>
            <input class="field" id="mcp-url" placeholder="可选；留空使用 stdio" value="${escAttr(capDraft.mcpUrl)}" />
          </div>
          <div class="form-row">
            <span class="field-label">启动命令</span>
            <input class="field" id="mcp-command" placeholder="stdio 可执行文件" value="${escAttr(capDraft.mcpCommand)}" />
          </div>
          <div class="form-row">
            <textarea class="field field-area" id="mcp-args" placeholder="参数（每行一个）">${esc(capDraft.mcpArgs)}</textarea>
            <textarea class="field field-area" id="mcp-env" placeholder="环境变量（每行 KEY=VALUE）">${esc(capDraft.mcpEnv)}</textarea>
          </div>
          <div class="form-row">
            <span class="section-spacer" style="flex:1"></span>
            <button class="primary-btn" data-action="addMCP">添加 MCP</button>
          </div>
        </div>
      `;
    } else if (!skeletonLoading) {
      const apps = capabilities.apps || [];
      body = `
        <div class="form-row">
          <span class="cap-desc">官方 app/list 返回的连接器与内置 Apps，启停写入专属 CODEX_HOME 配置</span>
          <button class="ghost-btn" data-action="refreshCapabilities">刷新 Apps</button>
        </div>
        ${apps.length ? apps.map((app) => `
          <div class="cap-card">
            <div class="cap-card-main">
              <div class="cap-title-row">
                <span class="cap-title">${esc(app.name)}</span>
                <span class="chip">${app.enabled ? "已启用" : "未启用"}</span>
                ${!app.accessible ? '<span class="chip">当前套餐不可用</span>' : ""}
              </div>
              ${app.description ? `<div class="cap-desc">${esc(app.description)}</div>` : ""}
              <div class="cap-path">${esc(app.id)}</div>
            </div>
            <button class="ghost-btn" data-action="toggleApp" data-app-id="${escAttr(app.id)}" ${app.accessible ? "" : "disabled"}>${app.enabled ? "停用" : "启用"}</button>
          </div>
        `).join("") : '<div class="empty-sidebar">暂无 Apps；重新授权官方套餐后会自动读取。</div>'}
      `;
    }

    return `
      <div class="modal-backdrop">
        <div class="modal-card">
          <div class="modal-header">
            <div class="modal-title">能力管理</div>
            ${capabilities.isRefreshing ? '<span class="spinner"></span>' : ""}
            <button class="icon-btn" data-action="refreshCapabilities" title="刷新">${icons.refresh}</button>
            <button class="icon-btn" data-action="closeCapabilities" title="关闭">${icons.x}</button>
          </div>
          <div class="modal-tabs">
            ${tabs.map((tab) => `<button class="tab-btn ${capTab === tab.id ? "active" : ""}" data-action="setCapTab" data-tab="${tab.id}">${tab.label}</button>`).join("")}
          </div>
          <div class="modal-body">
            ${capabilities.error ? `<div class="banner error">${esc(capabilities.error)}</div>` : ""}
            ${body}
          </div>
          <div class="modal-footer">
            <span class="cap-desc" style="margin-right:auto">Skills、Plugins、MCP 均保存在此客户端专属 CODEX_HOME，不读取 ~/.codex。</span>
            <button class="ghost-btn" data-action="closeCapabilities">关闭</button>
          </div>
        </div>
      </div>
    `;
  }

  function settingsSwitch(action, checked, extra = "") {
    return `<button class="settings-switch ${checked ? "on" : ""}" data-action="${escAttr(action)}" aria-pressed="${checked ? "true" : "false"}" ${extra}><span></span></button>`;
  }

  function settingsRow(title, description, control) {
    return `
      <div class="settings-row">
        <div class="settings-row-copy">
          <div class="settings-row-title">${esc(title)}</div>
          ${description ? `<div class="settings-row-desc">${esc(description)}</div>` : ""}
        </div>
        <div class="settings-row-control">${control}</div>
      </div>
    `;
  }

  function settingsSection(title, content) {
    return `<section class="settings-section"><h3>${esc(title)}</h3>${content}</section>`;
  }

  function renderSettingsModal() {
    const query = settingsSearch.trim().toLowerCase();
    const groups = settingsGroups.map((group) => ({
      ...group,
      items: group.items.filter((item) => !query || item.label.toLowerCase().includes(query)),
    })).filter((group) => group.items.length);
    const [title, description] = settingsTitles[settingsPage] || ["设置", ""];
    return `
      <div class="modal-backdrop settings-backdrop">
        <div class="settings-shell" role="dialog" aria-modal="true" aria-label="设置">
          <aside class="settings-sidebar">
            <button class="settings-back" data-action="closeLocalModal">← 返回应用</button>
            <div class="settings-search-wrap">
              ${icons.search}
              <input id="settings-search-input" placeholder="搜索" value="${escAttr(settingsSearch)}" autocomplete="off" />
            </div>
            <div class="settings-nav">
              ${groups.map((group) => `
                <div class="settings-group-title">${esc(group.title)}</div>
                ${group.items.map((item) => `
                  <button class="settings-nav-item ${settingsPage === item.id ? "active" : ""}" data-action="setSettingsPage" data-page="${escAttr(item.id)}">
                    ${icons[item.icon] || icons.settings}<span>${esc(item.label)}</span>
                  </button>
                `).join("")}
              `).join("")}
            </div>
          </aside>
          <main class="settings-content">
            <header class="settings-content-head">
              <div>
                <h2>${esc(title)}</h2>
                <p>${esc(description)}</p>
              </div>
              <button class="icon-btn" data-action="closeLocalModal" title="关闭设置">${icons.x}</button>
            </header>
            <div class="settings-content-scroll">${renderSettingsPage(settingsPage)}</div>
          </main>
        </div>
      </div>
    `;
  }

  function renderSettingsPage(page) {
    const forcedSkeleton = settingsSkeletonPage === page && Date.now() < settingsSkeletonUntil;
    const refreshingSkeleton = (
      (page === "voice" && state.voice.isRefreshingSettings) ||
      ((page === "configuration" || page === "personalization") && state.config.isRefreshing) ||
      (page === "import" && state.externalAgent?.isDetecting) ||
      (page === "archived" && state.archivedLoading) ||
      ((page === "plugins" || page === "connections") && state.capabilities?.isRefreshing) ||
      (page === "modelProviders" && state.connection.isRefreshingModels) ||
      (page === "git" && state.git?.isRefreshing)
    );
    if (forcedSkeleton || refreshingSkeleton) {
      return renderSettingsSkeleton();
    }
    if (page === "general") {
      const mode = state.permission.mode || "ask";
      const normalAccess = mode !== "read-only";
      const fullAccess = mode === "full-access";
      return `
        ${settingsSection("权限", [
          settingsRow("默认权限", "按默认权限读取和编辑工作区；需要额外权限时会请求批准。", settingsSwitch("toggleDefaultPermissions", normalAccess)),
          settingsRow("完全访问", "允许编辑本机任意文件并通过网络运行命令，不再逐次请求批准。", settingsSwitch("toggleFullAccess", fullAccess)),
        ].join(""))}
        ${settingsSection("通用", [
          settingsRow(
            "项目外新聊天的文件夹",
            "选择没有加入项目时的新聊天把文件放在哪里。",
            `<span class="settings-path" title="${escAttr(state.connection.defaultWorkingDirectory || "")}">${esc(state.connection.defaultWorkingDirectory || "")}</span><button class="ghost-btn" data-action="chooseDefaultWorkingDirectory">更改</button>`
          ),
          settingsRow(
            "应用语言",
            "菜单和控件使用的语言。当前版本固定中文，国际化切换后续开放。",
            `<select class="settings-select" disabled><option>中文（简体）</option></select>`
          ),
          settingsRow(
            "启动页",
            "选择启动客户端时默认打开的内容。",
            `<select id="settings-start-screen" class="settings-select"><option value="last" ${startScreen === "last" ? "selected" : ""}>上次会话</option><option value="new" ${startScreen === "new" ? "selected" : ""}>新聊天</option></select>`
          ),
          settingsRow("任务运行时防止电脑睡眠", "任务执行期间阻止系统空闲睡眠，避免网络中断。", settingsSwitch("togglePreventSleep", Boolean(state.connection.preventSleepWhileRunning))),
        ].join(""))}
      `;
    }
    if (page === "appearance") {
      return settingsSection("主题", settingsRow(
        "界面主题",
        "当前版本固定使用与 Codex 原生客户端一致的深色主题；其他主题待完整复刻后再开放。",
        `<select class="settings-select" disabled><option>深色</option></select>`
      ));
    }
    if (page === "notifications") {
      return settingsSection("任务提示", settingsRow(
        "任务完成时提示",
        "对话未处于前台查看状态时发送 macOS 通知；未查看的会话保留未读红点，并在应用图标显示未读会话数量。",
        settingsSwitch("toggleTaskNotifications", Boolean(state.connection.taskCompletionNotificationsEnabled))
      ));
    }
    if (page === "voice") {
      const voices = state.voice.voices || [];
      return `
        ${settingsSection("ChatGPT 语音", [
          settingsRow(
            "默认声音",
            voices.length ? "声音列表来自当前授权 ChatGPT 账号的官方 voiceSettings。" : "需要重新授权 ChatGPT 套餐后才能读取可用声音。",
            `<select id="settings-voice-select" class="settings-select" ${voices.length ? "" : "disabled"}>
              ${voices.map((voice) => `<option value="${escAttr(voice.voice)}" ${state.voice.selected === voice.voice ? "selected" : ""}>${esc(voice.name)}</option>`).join("") || '<option>暂不可用</option>'}
            </select>`
          ),
          settingsRow("语音对话", "使用官方 thread/realtime 协议进行语音对话。", `<button class="ghost-btn" data-action="toggleVoice">${state.voice.isPresented ? "结束语音" : "开始语音对话"}</button>`),
        ].join(""))}
      `;
    }
    if (page === "configuration") {
      const configPath = `${state.connection.codexHome || ""}/config.toml`;
      return `
        ${settingsSection("专属 Codex 配置", [
          settingsRow("模型提供商", "当前独立 ChatGPT Plus 使用的模型提供商。", `<span class="settings-value">${esc(state.config.modelProvider || "openai")}</span>`),
          settingsRow("CODEX_HOME", "项目和会话数据保存在此独立目录，不读取或修改 ~/.codex。", `<span class="settings-path">${esc(state.connection.codexHome || "")}</span>`),
          settingsRow("config.toml", "全局指令、模型默认值、MCP 与插件配置由官方 app-server 读写。", `<span class="settings-path">${esc(configPath)}</span><button class="ghost-btn" data-action="openMCPConfigFile">打开配置</button>`),
          settingsRow("配置同步", "从官方 config/read 重新读取当前有效配置。", `<button class="ghost-btn" data-action="refreshConfig">${state.config.isRefreshing ? "读取中..." : "重新读取"}</button>`),
        ].join(""))}
      `;
    }
    if (page === "personalization") {
      return settingsSection("全局指令", `
        <div class="settings-instruction-block">
          <p class="settings-row-desc">写入此客户端专属 CODEX_HOME/config.toml 的 developer_instructions，由官方 app-server 在新会话和后续回合加载。不会修改现有 ~/.codex。</p>
          <textarea id="global-instructions-input" class="field field-area global-instructions-input" placeholder="输入全局开发者指令…">${esc(configDraftInstructions !== null ? configDraftInstructions : (state.config.developerInstructions || ""))}</textarea>
          <div class="form-row">
            <button class="ghost-btn" data-action="refreshConfig">重新读取</button>
            <span style="flex:1"></span>
            <button class="primary-btn" data-action="saveGlobalInstructions">保存全局指令</button>
          </div>
        </div>
      `);
    }
    if (page === "keyboard") {
      return settingsSection("键盘快捷键", `
        <div class="shortcut-list">
          ${[
            ["⇧⌘M", "打开模型与等级选择"],
            ["⌘B", "显示或隐藏侧边栏"],
            ["⌘N", "新建聊天"],
            ["⌘,", "打开设置"],
            ["↵", "发送消息"],
            ["⇧↵", "输入换行"],
          ].map(([key, label]) => `<div class="shortcut-row"><span>${esc(label)}</span><kbd>${esc(key)}</kbd></div>`).join("")}
        </div>
      `);
    }
    if (page === "import") {
      const external = state.externalAgent || {};
      const items = external.items || [];
      const connectors = external.connectors || [];
      const selectedCount = externalAgentSelections.size;
      return settingsSection("导入其他智能体配置", `
        <div class="form-row">
          <span class="settings-row-desc">使用官方 externalAgentConfig/detect 与 externalAgentConfig/import。检测与导入均只写入当前专属 CODEX_HOME。</span>
          <button class="ghost-btn" data-action="detectExternalAgentConfig" ${external.isDetecting ? "disabled" : ""}>${external.isDetecting ? "检测中..." : "检测可导入配置"}</button>
        </div>
        ${external.message ? `<div class="settings-result ok">${esc(external.message)}</div>` : ""}
        ${external.error ? `<div class="settings-result error">${esc(external.error)}</div>` : ""}
        ${items.length ? `
          <div class="form-row import-toolbar">
            <span class="settings-row-desc">已发现 ${items.length} 项迁移内容，当前已选择 ${selectedCount} 项。</span>
            <button class="ghost-btn" data-action="selectAllExternalAgentItems">${selectedCount === items.length ? "取消全选" : "全选"}</button>
          </div>
          <div class="settings-list">
            ${items.map((item, index) => `
              <label class="settings-list-row import-list-row">
                <span class="import-checkbox-col"><input type="checkbox" data-external-index="${index}" ${externalAgentSelections.has(index) ? "checked" : ""} /></span>
                <span class="import-item-copy">
                  <strong>${esc(item.description || item.itemType || "迁移项")}</strong>
                  <small>${esc(item.itemType || "")}${item.cwd ? ` · ${esc(item.cwd)}` : ""}</small>
                </span>
              </label>
            `).join("")}
          </div>
        ` : (!external.isDetecting ? '<div class="settings-empty">尚未检测，或未发现可导入项。</div>' : "")}
        ${connectors.length ? `
          <div class="settings-subsection"><h4>检测到的连接器候选</h4>
            <div class="settings-list">${connectors.map((connector) => `
              <div class="settings-list-row"><div><strong>${esc(connector.name || "连接器")}</strong><small>${esc(connector.source || "")} · ${Number(connector.sessionCount || 0)} 个会话</small></div></div>
            `).join("")}</div>
          </div>
        ` : ""}
        <div class="form-row import-actions">
          <button class="primary-btn" data-action="importExternalAgentConfig" ${(!selectedCount || external.isImporting) ? "disabled" : ""}>${external.isImporting ? "导入中..." : "导入所选配置"}</button>
        </div>
      `);
    }
    if (page === "archived") {
      const rows = state.archivedThreads || [];
      return settingsSection("已归档聊天", `
        <div class="form-row"><span class="settings-row-desc">使用官方 thread/list(archived=true) 读取。</span><button class="ghost-btn" data-action="refreshArchivedThreads">${state.archivedLoading ? "读取中..." : "刷新"}</button></div>
        <div class="settings-list">
          ${rows.length ? rows.map((thread) => `
            <div class="settings-list-row">
              <div><strong>${esc(sessionTitle(thread))}</strong><small>${esc(thread.cwd || thread.shortId || "")}</small></div>
              <button class="ghost-btn" data-action="unarchiveThread" data-thread-id="${escAttr(thread.id)}">取消归档</button>
            </div>
          `).join("") : '<div class="settings-empty">没有已归档会话</div>'}
        </div>
      `);
    }
    if (page === "storage") {
      return settingsSection("设备存储", [
        settingsRow("CODEX_HOME", "专属运行时数据目录。", `<span class="settings-path">${esc(state.connection.codexHome || "")}</span><button class="ghost-btn" data-action="openPath" data-path="${escAttr(state.connection.codexHome || "")}">打开</button>`),
        settingsRow("SQLite 数据库", "项目、会话索引和状态数据库。", `<span class="settings-path">${esc(state.connection.projectDatabasePath || "")}</span><button class="ghost-btn" data-action="openPath" data-path="${escAttr(state.connection.projectDatabasePath || "")}">打开</button>`),
      ].join(""));
    }
    if (page === "plugins") {
      const total = (state.capabilities.plugins || []).length;
      return settingsSection("插件", settingsRow("已发现插件", `官方 plugin/list 返回 ${total} 个插件。`, `<button class="ghost-btn" data-action="openSettingsCapabilities" data-tab="1">管理插件</button>`));
    }
    if (page === "hooks") {
      const hooks = state.hooks || [];
      return settingsSection("Hooks", `
        <div class="form-row"><span class="settings-row-desc">来自官方 hooks/list，启停写入 hooks.state 配置。</span><button class="ghost-btn" data-action="refreshHooks">刷新</button></div>
        <div class="settings-list">
          ${hooks.length ? hooks.map((hook) => `
            <div class="settings-list-row">
              <div><strong>${esc(hook.eventName || hook.id)}</strong><small>${esc(hook.command || hook.sourcePath)}${hook.needsTrust ? " · 启用时将写入当前 trusted_hash" : ""}</small></div>
              ${settingsSwitch("toggleHook", hook.enabled, `data-hook-id="${escAttr(hook.id)}" ${hook.isManaged ? "disabled" : ""}`)}
            </div>
          `).join("") : '<div class="settings-empty">暂无 Hooks</div>'}
        </div>
      `);
    }
    if (page === "modelProviders") {
      const providers = state.modelProviders || [];
      return settingsSection("模型提供商", [
        settingsRow("当前提供商", "由官方 modelProvider/list 读取；默认提供商切换使用 modelProvider/default/set。", `<span class="settings-value">${esc(state.config.modelProvider || "openai")}</span><button class="ghost-btn" data-action="refreshModelProviders">刷新</button>`),
        settingsRow("已加载模型", `官方 model/list 返回 ${(state.models || []).length} 个可用模型。`, `<button class="ghost-btn" data-action="refreshModels">刷新模型目录</button>`),
        providers.length ? `<div class="settings-list">${providers.map((provider) => `
          <div class="settings-list-row">
            <div>
              <strong>${esc(provider.name || provider.id)}${provider.isDefault ? ' <span class="settings-badge">当前</span>' : ""}</strong>
              <small>${esc(provider.id)}${provider.baseURL ? ` · ${esc(provider.baseURL)}` : ""}${provider.settingsType ? ` · ${esc(provider.settingsType)}` : ""}</small>
            </div>
            ${provider.isDefault ? '<span class="settings-value">默认</span>' : (state.canChangeDefaultModelProvider ? `<button class="ghost-btn" data-action="setDefaultModelProvider" data-provider-id="${escAttr(provider.id)}">设为默认</button>` : '<span class="settings-value">由托管配置固定</span>')}
          </div>
        `).join("")}</div>` : '<div class="settings-empty">暂无可显示的模型提供商</div>',
      ].join(""));
    }
    if (page === "connections") {
      const count = (state.capabilities.apps || []).length;
      return settingsSection("连接", settingsRow("Apps 与连接器", `官方 app/list 返回 ${count} 个连接器。`, `<button class="ghost-btn" data-action="openSettingsCapabilities" data-tab="3">管理 Apps</button>`));
    }
    if (page === "codeReview") {
      const ready = Boolean(state.connection.isActiveThreadReady && !state.connection.isBusy);
      return `
        ${settingsSection("官方代码审查", `
          <div class="form-row"><span class="settings-row-desc">通过官方 review/start 在当前会话中启动审查；沿用当前模型、权限与工作区。</span><span class="settings-value">${esc(state.permission.label || "请求批准")}</span></div>
          <div class="settings-list">
            <div class="settings-list-row"><div><strong>未提交更改</strong><small>审查工作区中的已暂存、未暂存和未跟踪文件。</small></div><button class="ghost-btn" data-action="startReview" data-review-type="uncommittedChanges" ${ready ? "" : "disabled"}>开始审查</button></div>
            <div class="settings-list-row"><div><strong>与基准分支比较</strong><small>审查当前分支相对指定基准分支的差异。</small></div><div class="inline-control"><input id="review-base-branch-input" class="field field-small" value="main" placeholder="基准分支" ${ready ? "" : "disabled"} /><button class="ghost-btn" data-action="startReview" data-review-type="baseBranch" ${ready ? "" : "disabled"}>开始审查</button></div></div>
            <div class="settings-list-row review-custom-row"><div><strong>自定义审查</strong><small>通过 review/start 的 custom target 传入审查要求。</small><textarea id="review-custom-input" class="field field-area" rows="3" placeholder="例如：重点检查并发事务边界与异常处理" ${ready ? "" : "disabled"}></textarea></div><button class="ghost-btn" data-action="startReview" data-review-type="custom" ${ready ? "" : "disabled"}>开始审查</button></div>
          </div>
          ${ready ? "" : '<div class="settings-empty">请先打开并激活一个空闲会话。</div>'}
        `)}
      `;
    }
    if (page === "git") {
      const cwd = state.git?.path || state.selectedThread?.cwd || state.connection.defaultWorkingDirectory || "";
      const git = state.git || {};
      return settingsSection("Git", `
        ${settingsRow("当前工作目录", "通过官方 command/exec 在对应工作区执行 git status --short --branch。", `<span class="settings-path">${esc(cwd)}</span><button class="ghost-btn" data-action="refreshGitStatus" ${git.isRefreshing ? "disabled" : ""}>${git.isRefreshing ? "读取中..." : "刷新状态"}</button><button class="ghost-btn" data-action="openPath" data-path="${escAttr(cwd)}">打开目录</button>`)}
        ${git.error ? `<div class="settings-result error">${esc(git.error)}</div>` : ""}
        ${git.output ? `<pre class="git-status-output">${esc(git.output)}</pre>` : (!git.isRefreshing && !git.error ? '<div class="settings-empty">点击“刷新状态”读取当前工作区 Git 状态。</div>' : "")}
      `);
    }
    return `<div class="settings-empty">请选择左侧设置项</div>`;
  }

  function renderLocalModal() {
    if (localModal === "renameThread") {
      const thread = [...(state.threads || []), ...(state.archivedThreads || [])].find((item) => item.id === renameThreadId);
      return `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header"><div class="modal-title">重命名会话</div><button class="icon-btn" data-action="closeLocalModal">${icons.x}</button></div>
            <div class="modal-body">
              <div class="form-field">
                <label for="thread-rename-input">会话名称</label>
                <input id="thread-rename-input" class="field" maxlength="160" value="${escAttr(renameThreadName || thread?.title || "")}" autocomplete="off" />
              </div>
            </div>
            <div class="modal-footer">
              <button class="ghost-btn" data-action="closeLocalModal">取消</button>
              <button class="primary-btn" data-action="submitRenameThread" data-thread-id="${escAttr(renameThreadId || "")}">保存</button>
            </div>
          </div>
        </div>
      `;
    }
    if (localModal === "deleteThread") {
      const thread = (state.threads || []).find((item) => item.id === deleteThreadId);
      return `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header"><div class="modal-title">删除会话</div><button class="icon-btn" data-action="closeLocalModal">${icons.x}</button></div>
            <div class="modal-body">
              <div class="cap-desc">确认删除会话“${esc(thread ? sessionTitle(thread) : "未命名会话")}”？该操作通过官方 thread/delete 执行，删除后不可恢复。</div>
            </div>
            <div class="modal-footer">
              <button class="ghost-btn" data-action="closeLocalModal">取消</button>
              <button class="ghost-btn danger" data-action="confirmDeleteThread" data-thread-id="${escAttr(deleteThreadId || "")}">删除会话</button>
            </div>
          </div>
        </div>
      `;
    }
    if (localModal === "uninstallPlugin") {
      const plugin = (state.capabilities.plugins || []).find((item) => item.id === pluginUninstallId || item.pluginID === pluginUninstallId);
      return `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header"><div class="modal-title">卸载插件</div><button class="icon-btn" data-action="closeLocalModal">${icons.x}</button></div>
            <div class="modal-body"><div class="cap-desc">确认卸载插件“${esc(plugin?.name || pluginUninstallId || "")}”？插件文件将从当前 ChatGPT Plus 专属 CODEX_HOME 移除，不会影响现有 Codex 客户端。</div></div>
            <div class="modal-footer"><button class="ghost-btn" data-action="closeLocalModal">取消</button><button class="ghost-btn danger" data-action="confirmUninstallPlugin" data-plugin-id="${escAttr(pluginUninstallId || "")}">卸载插件</button></div>
          </div>
        </div>
      `;
    }
    if (localModal === "search") {
      const search = state.threadSearch || {};
      const results = search.results || [];
      return `
        <div class="modal-backdrop">
          <div class="modal-card small search-modal-card">
            <div class="modal-header"><div class="modal-title">搜索会话</div><button class="icon-btn" data-action="closeLocalModal">${icons.x}</button></div>
            <div class="modal-body">
              <div class="search-field-wrap">
                ${icons.search}
                <input id="thread-search-input" class="field search-field" placeholder="搜索标题、消息内容…" value="${escAttr(threadSearchQuery)}" autocomplete="off" />
                ${search.isSearching ? '<span class="spinner mini-spinner"></span>' : ""}
              </div>
              ${search.error ? `<div class="task-panel-error">${esc(search.error)}</div>` : ""}
              <div class="search-results">
                ${results.length ? results.map((item) => `
                  <button class="search-result-row" data-action="selectThread" data-thread-id="${escAttr(item.id)}">
                    <div class="search-result-title">${esc(item.thread ? sessionTitle(item.thread) : "未命名会话")}</div>
                    <div class="search-result-snippet">${esc(item.snippet || item.thread?.preview || "")}</div>
                    <div class="search-result-meta">${esc(item.thread?.cwd || "")}</div>
                  </button>
                `).join("") : '<div class="empty-sidebar">输入关键词后，将通过官方 thread/search 搜索本地会话。</div>'}
              </div>
            </div>
            <div class="modal-footer"><button class="ghost-btn" data-action="closeLocalModal">关闭</button></div>
          </div>
        </div>
      `;
    }
    if (localModal === "deleteProject") {
      const project = state.projects.find((item) => item.id === deleteProjectId);
      return `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header"><div class="modal-title">删除项目</div><button class="icon-btn" data-action="closeLocalModal">${icons.x}</button></div>
            <div class="modal-body">
              <div class="cap-desc">确认删除项目“${esc(project?.name || "未命名项目")}”？只会删除 ChatGPT Plus 专属 SQLite 中的项目分组和会话关联，不会删除磁盘文件，也不会影响现有 Codex 客户端。</div>
            </div>
            <div class="modal-footer">
              <button class="ghost-btn" data-action="closeLocalModal">取消</button>
              <button class="ghost-btn danger" data-action="confirmDeleteProject" data-project-id="${escAttr(deleteProjectId || "")}">删除项目</button>
            </div>
          </div>
        </div>
      `;
    }
    if (localModal === "deleteOAuthBridge") {
      const service = (state.oauthBridge?.services || []).find((item) => item.id === oauthBridgeDeleteId);
      const name = service?.name || oauthBridgeDeleteId || "未命名桥接服务";
      const mappedCount = (service?.mappedApplications || []).length;
      return `
        <div class="modal-backdrop">
          <div class="modal-card small">
            <div class="modal-header"><div class="modal-title">删除桥接服务</div><button class="icon-btn" data-action="oauthBridgeCloseDelete">${icons.x}</button></div>
            <div class="modal-body">
              <div class="cap-desc">确认删除桥接服务“${esc(name)}”？该操作会停止服务并删除本地配置与 LaunchAgent。${mappedCount ? `仍有 ${mappedCount} 个 CC Switch 供应商映射引用该服务，请先在 CC Switch 中移除映射后再删除。` : "该服务当前没有 CC Switch 映射，将只删除桥接服务本身。"}</div>
            </div>
            <div class="modal-footer">
              <button class="ghost-btn" data-action="oauthBridgeCloseDelete">取消</button>
              <button class="ghost-btn danger" data-action="oauthBridgeConfirmDelete" data-service-id="${escAttr(oauthBridgeDeleteId || "")}" ${mappedCount ? "disabled" : ""}>删除桥接服务</button>
            </div>
          </div>
        </div>
      `;
    }
    if (localModal === "more") {
      return renderSettingsModal();
    }
    if (localModal === "dot") {
      const dot = state.dot || {};
      const messages = dot.messages || [];
      return `
        <div class="modal-backdrop">
          <div class="modal-card dot-modal-card">
            <div class="modal-header">
              <div class="dot-title-wrap"><span class="dot-avatar">${icons.dot}</span><div><div class="modal-title">${esc(dot.profileName || "Dot")}</div><div class="cap-desc">ChatGPT 账号级 Dot 消息</div></div></div>
              <button class="icon-btn" data-action="refreshDot" title="刷新">${icons.refresh}</button>
              <button class="icon-btn" data-action="closeLocalModal" title="关闭">${icons.x}</button>
            </div>
            <div class="modal-body dot-body">
              ${dot.needsSetup ? renderDotSetupNotice() : (dot.error ? `
                <div class="task-panel-error">
                  ${esc(dot.error)}
                  ${!state.connection.usesNativeChatGPTAuth ? '<div style="margin-top:8px"><button class="primary-btn" data-action="reauthorize">重新授权 ChatGPT 套餐</button></div>' : ""}
                </div>
              ` : "")}
              ${dot.isLoading && !messages.length ? renderDotSkeleton() : ""}
              ${messages.length ? `
                <div class="dot-message-list">
                  ${messages.map((message) => `
                    <div class="dot-message ${message.isOwn ? "own" : ""}">
                      <div class="dot-message-author">${esc(message.author || "Dot")}</div>
                      <div class="dot-message-bubble">${esc(message.text || "")}</div>
                    </div>
                  `).join("")}
                </div>
              ` : (!dot.isLoading && !dot.error && !dot.needsSetup ? '<div class="settings-empty">还没有 Dot 消息</div>' : "")}
            </div>
            <div class="dot-composer">
              <textarea id="dot-message-input" class="dot-input" placeholder="${dot.needsSetup ? "请先在 ChatGPT 网页版创建 Dot…" : "给 Dot 发消息…"}" ${dot.isSending || !dot.isLoaded ? "disabled" : ""}></textarea>
              <button class="send-btn" data-action="sendDotMessage" ${dot.isSending || !dot.isLoaded ? "disabled" : ""}>${icons.send}</button>
            </div>
          </div>
        </div>
      `;
    }
    return "";
  }

  function filterEnvPopoverOptions(value) {
    const query = String(value || "").trim().toLowerCase();
    const options = [...document.querySelectorAll(".env-popover-options .env-popover-option[data-search-text]")];
    let visible = 0;
    for (const option of options) {
      const matched = !query || String(option.dataset.searchText || "").includes(query);
      option.hidden = !matched;
      if (matched) visible += 1;
    }
    const empty = document.querySelector(".env-search-empty");
    if (empty) empty.hidden = visible > 0;
  }

  function renderPopover() {
    const root = $("#popover-root");
    if (messageMenu) {
      root.innerHTML = `
        <div class="popover codex-message-menu" style="left:${Math.max(8, messageMenu.x)}px; top:${messageMenu.y}px">
          <button data-action="copyText" data-copy-id="${escAttr(messageMenu.copyId)}">${icons.copy}<span>复制回复</span></button>
          <button data-action="copyText" data-copy-id="${escAttr(messageMenu.copyId)}" data-copy-markdown="1">${icons.clipboard}<span>复制为 Markdown</span></button>
          <div class="popover-divider"></div>
          <button data-action="messageFeedback" data-rating="up">${icons.check}<span>有帮助</span></button>
          <button data-action="messageFeedback" data-rating="down">${icons.alert}<span>没有帮助</span></button>
        </div>
      `;
      return;
    }
    if (recentMenu) {
      const pendingUnreadCount = unreadThreadCount();
      root.innerHTML = `
        <div class="popover recent-action-popover" style="left:${Math.max(8, recentMenu.x)}px; top:${recentMenu.y}px">
          <button data-action="newChat">${icons.compose}<span>新建聊天</span></button>
          <button data-action="localDot">${icons.dot}<span>本地 Dot</span></button>
          <button data-action="openPlugins">${icons.plugin}<span>本地插件</span></button>
          <button data-action="refreshThreads">${icons.refresh}<span>刷新会话</span></button>
          <button data-action="clearAllUnreads" ${pendingUnreadCount > 0 ? "" : "disabled"}>${icons.check}<span>全部标为已读</span>${pendingUnreadCount > 0 ? `<span class="popover-count">${pendingUnreadCount}</span>` : ""}</button>
          <button data-action="openMore" data-page="archived">${icons.folder}<span>已归档聊天</span></button>
          <div class="popover-divider"></div>
          <button data-action="openPath" data-path="${escAttr(state.connection.defaultWorkingDirectory || state.selectedThread?.cwd || "")}">${icons.folder}<span>打开默认目录</span></button>
          <button data-action="revealPath" data-path="${escAttr(state.connection.defaultWorkingDirectory || state.selectedThread?.cwd || "")}">${icons.folder}<span>在 Finder 中显示</span></button>
        </div>
      `;
      return;
    }
    if (threadMenu) {
      const thread = [...(state.threads || []), ...(state.archivedThreads || [])].find((item) => item.id === threadMenu.id);
      if (!thread) {
        threadMenu = null;
        root.innerHTML = "";
        return;
      }
      const archived = (state.archivedThreads || []).some((item) => item.id === thread.id);
      const unread = isThreadUnread(thread);
      const threadRoot = String(thread.cwd || state.selectedThread?.cwd || "");
      root.innerHTML = `
        <div class="popover thread-action-popover ${threadMenu.header ? "header-thread-popover" : ""}" style="left:${Math.max(8, threadMenu.x)}px; top:${threadMenu.y}px">
          <button data-action="openRenameThread" data-thread-id="${escAttr(thread.id)}">${icons.compose}<span>重命名…</span></button>
          <button data-action="${unread ? "markThreadRead" : "markThreadUnread"}" data-thread-id="${escAttr(thread.id)}">${unread ? icons.check : icons.chat}<span>${unread ? "标记为已读" : "标记为未读"}</span></button>
          ${!archived ? `<button data-action="forkThread" data-thread-id="${escAttr(thread.id)}">${icons.copy}<span>创建副本（Fork）</span></button>` : ""}
          <button data-action="openPath" data-path="${escAttr(threadRoot)}" ${threadRoot ? "" : "disabled"}>${icons.folder}<span>打开目录</span></button>
          <button data-action="revealPath" data-path="${escAttr(threadRoot)}" ${threadRoot ? "" : "disabled"}>${icons.folder}<span>在 Finder 中显示</span></button>
          <button data-action="copyPath" data-path="${escAttr(threadRoot)}" ${threadRoot ? "" : "disabled"}>${icons.copy}<span>复制路径</span></button>
          <div class="popover-divider"></div>
          ${!archived
            ? `<button data-action="archiveThread" data-thread-id="${escAttr(thread.id)}">${icons.folder}<span>归档会话</span></button>`
            : `<button data-action="unarchiveThread" data-thread-id="${escAttr(thread.id)}">${icons.refresh}<span>取消归档</span></button>`}
          <div class="popover-divider"></div>
          <button class="danger" data-action="deleteThread" data-thread-id="${escAttr(thread.id)}">${icons.x}<span>删除会话</span></button>
        </div>
      `;
      return;
    }
    if (accountMenu) {
      const signedIn = Boolean(state.auth.isAuthenticated);
      const accountName = state.auth.name || state.auth.email || "ChatGPT Plus";
      const submenu = accountMenu.submenu || "";
      const accounts = Array.isArray(state.auth.accounts) ? state.auth.accounts : [];
      const activeAccount = accounts.find((account) => account.isActive) || {
        id: "active",
        email: state.auth.email || "",
        name: state.auth.name || "",
        planType: state.auth.planType || "",
        avatarUrl: state.auth.avatarUrl || "",
        avatarColorKey: state.auth.avatarColorKey || "",
        isActive: true,
      };
      const accountRows = (accounts.length ? accounts : [activeAccount]).map((account) => {
        const displayName = account.name || account.email || "个人账户";
        const detail = [account.email || "", accountPlanLabel(account.planType) === "个人账户" ? "" : accountPlanLabel(account.planType)].filter(Boolean).join(" · ");
        return `
          <button class="account-switch-row ${account.isActive ? "selected" : ""}" data-action="switchAccount" data-account-id="${escAttr(account.id || "")}" ${state.auth.isSwitchingAccount || account.isActive ? "disabled" : ""}>
            ${avatarMarkup({ ...accountAvatarInfo(account), className: "account-switch-avatar" })}
            <span class="account-switch-copy"><strong>${esc(displayName)}</strong>${detail ? `<small>${esc(detail)}</small>` : ""}</span>
            ${account.isActive ? `<span class="account-switch-check">${icons.check}</span>` : ""}
          </button>
        `;
      }).join("");
      root.innerHTML = `
        ${signedIn ? `
          <div class="account-menu-shell">
            <div class="account-menu-panel account-menu-primary">
              <button class="account-menu-identity ${submenu === "accounts" ? "selected" : ""}" data-action="toggleAccountList" aria-expanded="${submenu === "accounts" ? "true" : "false"}">
                ${currentAvatarMarkup()}
                <div class="account-popover-copy">
                  <strong>${esc(accountName)}</strong>
                  <small>${esc(planLabel())}</small>
                </div>
                <span class="menu-chevron">${icons.chevronRight}</span>
              </button>
              <div class="account-menu-divider"></div>
              <button data-action="openClientPage" data-page="upgradePlan">${icons.sparkle}<span>升级订阅套餐</span></button>
              <button data-action="openMore" data-page="personalization">${icons.sliders}<span>个性化</span></button>
              <button data-action="openClientPage" data-page="accountProfile">${icons.user}<span>个人资料</span></button>
              <button data-action="openMore" data-page="general">${icons.settings}<span>设置</span></button>
              <div class="account-menu-divider"></div>
              <button class="${submenu === "help" ? "selected" : ""}" data-action="toggleAccountHelp">${icons.help}<span>帮助</span><span class="menu-chevron">${icons.chevronRight}</span></button>
              <button class="danger" data-action="signOut">${icons.logout}<span>退出登录</span></button>
            </div>
            ${submenu === "accounts" ? `
              <div class="account-menu-panel account-menu-secondary account-switch-panel" aria-label="切换账号">
                <div class="account-switch-email">${icons.user}<span>${esc(activeAccount.email || state.auth.email || "ChatGPT 账号")}</span></div>
                <div class="account-menu-divider"></div>
                <div class="account-switch-list">
                  ${accountRows}
                  ${state.auth.isSwitchingAccount ? `<div class="account-switch-progress"><span class="spinner mini-spinner"></span><span>正在切换账号并刷新全部账号数据...</span></div>` : ""}
                </div>
                <div class="account-menu-divider"></div>
                <button class="account-add-row" data-action="addAccount" ${state.auth.isAddingAccount || state.auth.isSwitchingAccount ? "disabled" : ""}>
                  ${state.auth.isAddingAccount ? '<span class="spinner mini-spinner"></span>' : icons.plus}<span>${state.auth.isAddingAccount ? "等待浏览器完成授权..." : "添加账户"}</span>
                </button>
              </div>
            ` : ""}
            ${submenu === "help" ? `
              <div class="account-menu-panel account-menu-secondary">
                <button data-action="openClientPage" data-page="helpCenter"><span class="menu-icon">${icons.help}</span><span>帮助中心</span></button>
                <button data-action="openClientPage" data-page="privacyCenter"><span class="menu-icon">${icons.clipboard}</span><span>隐私中心</span></button>
                <button data-action="openClientPage" data-page="releaseNotes"><span class="menu-icon">${icons.clipboard}</span><span>更新日志</span></button>
                <button data-action="openExternalURL" data-url="https://openai.com/chatgpt/download/"><span class="menu-icon">${icons.download}</span><span>下载应用</span></button>
                <button data-action="openMore" data-page="keyboard"><span class="menu-icon">${icons.keyboard}</span><span>键盘快捷键</span><span class="menu-shortcut">⌘/</span></button>
                <div class="account-menu-divider"></div>
                <button data-action="openClientPage" data-page="termsOfUse"><span class="menu-icon">${icons.clipboard}</span><span>服务条款</span></button>
                <button data-action="openClientPage" data-page="privacyPolicy"><span class="menu-icon">${icons.help}</span><span>隐私政策</span></button>
                <button data-action="openClientPage" data-page="reportProblem"><span class="menu-icon">${icons.alert}</span><span>报告错误</span></button>
              </div>
            ` : ""}
          </div>
        ` : `
          <div class="account-popover">
            <div class="account-popover-head">
              ${currentAvatarMarkup()}
              <div class="account-popover-copy">
                <strong>${esc(accountName)}</strong>
                <small>使用 ChatGPT 账号登录</small>
              </div>
            </div>
            <div class="popover-divider"></div>
            <button data-action="signIn">${icons.cloud}<span>使用 ChatGPT 登录</span></button>
            ${accounts.length > 1 ? accounts.map((account) => `<button data-action="signInSavedAccount" data-account-id="${escAttr(account.id || "")}">${icons.user}<span>${esc(account.email || account.name || "已保存账号")}</span></button>`).join("") : ""}
            <button data-action="openMore">${icons.settings}<span>设置</span></button>
          </div>
        `}
      `;
      return;
    }
    if (permissionMenu) {
      const modes = state.permission.modes?.length ? state.permission.modes : [
        { id: "read-only", label: "只读", description: "仅允许读取项目内容" },
        { id: "ask", label: "请求批准", description: "工作区写入和命令执行前请求批准" },
        { id: "full-access", label: "完全访问", description: "允许本机修改和命令执行" },
      ];
      root.innerHTML = `
        <div class="popover permission-popover" style="left:${Math.max(8, permissionMenu.left)}px; bottom:${permissionMenu.bottom}px">
          <div class="permission-popover-head">
            <span>应如何批准 ChatGPT 操作？</span>
            <button class="permission-help-link" data-action="openExternalURL" data-url="https://help.openai.com/">了解更多</button>
          </div>
          ${modes.map((mode) => `
            <button class="permission-option mode-${escAttr(mode.id)} ${state.permission.mode === mode.id ? "selected" : ""}" data-action="selectPermission" data-mode="${escAttr(mode.id)}">
              <span class="permission-option-copy">
                <strong>${esc(mode.label)}</strong>
                <small>${esc(mode.description || "")}</small>
              </span>
              <span class="permission-option-check">${state.permission.mode === mode.id ? icons.check : ""}</span>
            </button>
          `).join("")}
        </div>
      `;
      return;
    }
    if (envMenu) {
      const projects = orderedProjects();
      if (envMenu.kind === "location") {
        root.innerHTML = `
          <div class="popover env-popover env-location-popover" role="menu" style="left:${Math.max(8, envMenu.left)}px; bottom:${envMenu.bottom}px">
            <label class="env-popover-search">
              ${icons.search}
              <input id="location-search-input" class="env-popover-search-input" placeholder="工作位置" autocomplete="off" spellcheck="false" />
            </label>
            <div class="popover-divider"></div>
            <div class="env-popover-options">
              <button class="env-popover-option selected" role="menuitemradio" aria-checked="true" data-action="selectEnvLocation" data-search-text="此计算机 local computer 本机">
                ${icons.computer}<span>此计算机</span><span class="env-option-check">${icons.check}</span>
              </button>
              <div class="env-search-empty" hidden>没有匹配的位置</div>
            </div>
          </div>
        `;
      } else {
        root.innerHTML = `
          <div class="popover env-popover env-project-popover" role="menu" style="left:${Math.max(8, envMenu.left)}px; bottom:${envMenu.bottom}px">
            <label class="env-popover-search">
              ${icons.search}
              <input id="project-search-input" class="env-popover-search-input" placeholder="搜索项目" autocomplete="off" spellcheck="false" />
            </label>
            <div class="popover-divider"></div>
            <div class="env-popover-options">
              ${projects.map((project) => {
                const roots = [project.primaryRoot || "", ...(project.roots || [])].filter(Boolean).join(" ");
                const selected = state.selectedProjectID === project.id;
                return `<button class="env-popover-option ${selected ? "selected" : ""}" role="menuitemradio" aria-checked="${selected ? "true" : "false"}" data-action="selectEnvProject" data-project-id="${escAttr(project.id)}" data-search-text="${escAttr(`${project.name || ""} ${roots}`.toLowerCase())}">
                  ${icons.folder}<span class="env-option-label">${esc(project.name)}</span>${selected ? `<span class="env-option-check">${icons.check}</span>` : ""}
                </button>`;
              }).join("")}
              <div class="env-search-empty" hidden>没有匹配的项目</div>
            </div>
            <div class="popover-divider"></div>
            <div class="env-popover-actions">
              <button role="menuitem" data-action="openCreateProjectModal">${icons.plus}<span>新建项目</span></button>
              <button class="${!state.selectedProjectID ? "selected" : ""}" role="menuitemradio" aria-checked="${!state.selectedProjectID ? "true" : "false"}" data-action="selectEnvProject" data-project-id="">${icons.x}<span>不在项目中工作</span></button>
            </div>
          </div>
        `;
      }
      requestAnimationFrame(() => root.querySelector(".env-popover-search-input")?.focus());
      return;
    }
    if (projectMenu) {
      const project = state.projects.find((p) => p.id === projectMenu.id);
      if (!project) {
        projectMenu = null;
        root.innerHTML = "";
        return;
      }
      const roots = project.roots || [];
      const primaryRoot = project.primaryRoot || roots[0] || "";
      const pinned = isProjectPinned(project.id);
      root.innerHTML = `
        <div class="popover" style="left:${Math.max(8, projectMenu.x)}px; top:${projectMenu.y}px">
          <button data-action="createThreadInProject" data-project-id="${escAttr(project.id)}">${icons.compose}<span>新建会话</span></button>
          <button data-action="toggleProjectPinned" data-project-id="${escAttr(project.id)}">${pinned ? icons.pinOff : icons.pin}<span>${pinned ? "取消置顶" : "置顶项目"}</span></button>
          <button data-action="editProject" data-project-id="${escAttr(project.id)}">${icons.folder}<span>项目设置</span></button>
          <button data-action="addRootToProject" data-project-id="${escAttr(project.id)}">${icons.folderPlus}<span>添加文件夹…</span></button>
          <button data-action="openPath" data-path="${escAttr(primaryRoot)}" ${primaryRoot ? "" : "disabled"}>${icons.folder}<span>打开目录</span></button>
          <button data-action="revealPath" data-path="${escAttr(primaryRoot)}" ${primaryRoot ? "" : "disabled"}>${icons.folder}<span>在 Finder 中显示</span></button>
          <button data-action="copyPath" data-path="${escAttr(primaryRoot)}" ${primaryRoot ? "" : "disabled"}>${icons.copy}<span>复制路径</span></button>
          ${roots.length > 1 ? roots.slice(1).map((rootPath) => `<button data-action="setPrimaryRoot" data-project-id="${escAttr(project.id)}" data-path="${escAttr(rootPath)}">${icons.check}<span>设为主目录：${esc(rootPath.split("/").pop() || rootPath)}</span></button>`).join("") : ""}
          <div class="popover-divider"></div>
          <button class="danger" data-action="deleteProject" data-project-id="${escAttr(project.id)}">${icons.x}<span>删除项目</span></button>
        </div>
      `;
      return;
    }
    if (modelMenu) {
      const models = state.models || [];
      const selectedModel = currentModel();
      const efforts = selectedModel?.supportedReasoningEfforts || [];
      const serviceTiers = selectedModel?.serviceTiers || [];
      const selectedEffort = state.connection.selectedReasoningEffort || selectedModel?.defaultReasoningEffort || efforts[0] || "";
      const selectedIndex = Math.max(0, efforts.indexOf(selectedEffort));
      if (modelMenu.stage === "picker") {
        const mainModels = models.filter((model) => !model.upgrade && model.retirementAt == null);
        const legacyModels = models.filter((model) => model.upgrade || model.retirementAt != null);
        const pickerWidth = 256;
        const legacyWidth = 280;
        const totalPickerWidth = pickerWidth + (modelMenu.legacyOpen && legacyModels.length ? legacyWidth + 6 : 0);
        const preferredPickerLeft = modelMenu.left + (modelMenu.width || 0) - pickerWidth;
        const pickerLeft = Math.max(8, Math.min(window.innerWidth - totalPickerWidth - 8, preferredPickerLeft));
        root.innerHTML = `
          <div class="model-picker-layout ${modelMenu.legacyOpen ? "with-legacy" : ""}" style="left:${pickerLeft}px; bottom:${modelMenu.bottom}px">
            <div class="model-picker-column model-picker-main">
              <div class="model-picker-caption">选择模型</div>
              ${mainModels.map((model) => `
                <button class="model-picker-row ${state.selectedModelSlug === model.slug ? "selected" : ""}" data-action="selectModel" data-slug="${escAttr(model.slug)}">
                  <span>${esc(model.displayName)}</span>
                  <span class="model-picker-check">${state.selectedModelSlug === model.slug ? "✓" : ""}</span>
                </button>
              `).join("")}
              ${serviceTiers.length ? `
                <div class="model-picker-divider"></div>
                <div class="model-picker-caption">处理速度</div>
                <button class="model-picker-row ${!state.connection.selectedServiceTier ? "selected" : ""}" data-action="selectServiceTier" data-tier="">
                  <span>默认速度</span>
                  <span class="model-picker-check">${!state.connection.selectedServiceTier ? "✓" : ""}</span>
                </button>
                ${serviceTiers.map((tier) => `
                  <button class="model-picker-row ${state.connection.selectedServiceTier === tier.id ? "selected" : ""}" data-action="selectServiceTier" data-tier="${escAttr(tier.id)}" title="${escAttr(tier.description || "")}">
                    <span>${esc(serviceTierLabel(tier.id) || tier.name || tier.id)}</span>
                    <span class="model-picker-check">${state.connection.selectedServiceTier === tier.id ? "✓" : ""}</span>
                  </button>
                `).join("")}
              ` : ""}
              ${legacyModels.length ? `
                <div class="model-picker-divider"></div>
                <button class="model-picker-row legacy-entry ${modelMenu.legacyOpen ? "selected" : ""}" data-action="showLegacyModels">
                  <span>旧版模型</span><span>›</span>
                </button>
              ` : ""}
            </div>
            ${modelMenu.legacyOpen && legacyModels.length ? `
              <div class="model-picker-column model-picker-legacy">
                ${legacyModels.map((model) => {
                  const retirement = formatRetirement(model.retirementAt, model.upgradeCopy || "");
                  return `
                    <button class="model-picker-row legacy-model ${state.selectedModelSlug === model.slug ? "selected" : ""}" data-action="selectModel" data-slug="${escAttr(model.slug)}">
                      <span class="model-picker-copy">
                        <strong>${esc(model.displayName)}</strong>
                        ${retirement ? `<small>${esc(retirement)}</small>` : ""}
                      </span>
                      <span class="model-picker-check">${state.selectedModelSlug === model.slug ? "✓" : ""}</span>
                    </button>
                  `;
                }).join("")}
              </div>
            ` : ""}
          </div>
        `;
        return;
      }
      const { positions, fill } = dialGeometry(efforts, selectedIndex);
      const rightOffset = Math.max(8, window.innerWidth - (modelMenu.left + (modelMenu.width || 0)));
      root.innerHTML = `
        <div class="model-dial-popover" style="right:${rightOffset}px; bottom:${modelMenu.bottom}px">
          <div class="model-dial-head">
            <span class="model-dial-icon">${icons.bolt}</span>
            <button class="model-dial-label" data-action="openFullModelPicker">
              <span id="model-dial-effort-text" class="model-dial-effort">${esc(reasoningLabel(selectedEffort) || "推理强度")}</span>
              <span id="model-dial-label-text" class="model-dial-model">${esc(shortModelName(selectedModel))} ›</span>
            </button>
          </div>
          ${efforts.length ? `
            <div class="model-dial-track" style="--dial-fill:${fill}" aria-label="模型等级">
              ${efforts.map((effort, index) => `<span class="model-dial-dot ${index === selectedIndex ? "active" : ""}" style="left:${positions[index]}"></span>`).join("")}
              <input id="model-dial-range" class="model-dial-range" type="range" min="0" max="${Math.max(0, efforts.length - 1)}" step="1" value="${selectedIndex}" />
            </div>
          ` : `<div class="model-dial-empty">当前模型目录未提供可切换等级</div>`}
        </div>
      `;
      return;
    }
    if (root.childNodes.length) root.innerHTML = "";
  }

  function autoResize(textarea) {
    textarea.style.height = "auto";
    textarea.style.height = `${Math.min(textarea.scrollHeight, 160)}px`;
  }

  function submitComposer() {
    const text = composerDraft.trim();
    if (!text && !composerAttachments.length) return;
    if (text.startsWith("/") && !composerAttachments.length) {
      executeSlashCommand(text);
      return;
    }
    forceScrollToBottom = true;
    send("sendPrompt", {
      text,
      attachments: composerAttachments.map((item) => item.path),
    });
    composerDraft = "";
    composerAttachments = [];
    slashMenuDismissed = false;
    slashSelectionIndex = 0;
    const input = $("#composer-input");
    if (input) input.value = "";
    updateSlashMenu();
  }

  function isImeComposingEvent(event) {
    return Boolean(
      imeCompositionActive ||
      event?.isComposing ||
      event?.keyCode === 229 ||
      event?.which === 229 ||
      (Date.now() - lastImeCompositionEndedAt < 120)
    );
  }

  function shouldSubmitOnEnter(event) {
    return event?.key === "Enter" && !event.shiftKey && !isImeComposingEvent(event);
  }

  window.__nativeAttachmentsSelected = (items) => {
    if (!Array.isArray(items)) return;
    const known = new Set(composerAttachments.map((item) => item.path));
    for (const item of items) {
      if (!item?.path || known.has(item.path)) continue;
      known.add(item.path);
      composerAttachments.push({
        path: String(item.path),
        name: String(item.name || item.path.split("/").pop() || "附件"),
        kind: String(item.kind || "file"),
      });
    }
    render();
  };

  window.__nativeOpenSettings = () => {
    localModal = "more";
    settingsPage = "general";
    settingsSearch = "";
    renderModal();
  };

  window.__nativeVisualizationOpened = (result) => {
    if (!result) return;
    if (!result.ok) {
      toast(result.error || "无法打开可视化", "error");
      return;
    }
    visualizationModal = {
      title: result.title || "可视化",
      file: result.file || "",
      html: result.html || "",
      viewerPath: result.viewerPath || "",
    };
    renderModal();
  };

  window.__nativeProjectFoldersSelected = (selectedPaths) => {
    if (!projectModal || !Array.isArray(selectedPaths)) return;
    const roots = [...(projectModal.roots || [])];
    const known = new Set(roots.map((item) => String(item).replace(/\/+$/, "")));
    for (const raw of selectedPaths) {
      const normalized = String(raw || "").replace(/\/+$/, "");
      if (!normalized || known.has(normalized)) continue;
      known.add(normalized);
      roots.push(normalized);
    }
    projectModal.roots = roots;
    if (!projectModal.name.trim() && roots.length) {
      projectModal.name = roots[0].split("/").filter(Boolean).pop() || "";
    }
    renderModal();
  };

  function syncVoiceRuntimeFromState() {
    const phase = state.voice?.phase || "idle";
    voiceAudioReady = ["listening", "speaking", "thinking"].includes(phase);
    if (!state.voice?.isPresented || phase === "error" || phase === "idle" || phase === "stopping") {
      stopVoiceCapture();
      if (!state.voice?.isPresented || phase === "idle") stopVoicePlayback();
    }
  }

  function sampleVoiceAt(input, position, previous) {
    if (position <= -1) return previous;
    if (position < 0) return previous + (input[0] - previous) * (position + 1);
    const index = Math.floor(position);
    const fraction = position - index;
    const first = input[index] || 0;
    const second = index + 1 < input.length ? input[index + 1] : first;
    return first + (second - first) * fraction;
  }

  function downsampleVoiceChunk(input, inputRate, outputRate) {
    if (!voiceCapture) return new Float32Array(0);
    const ratio = inputRate / outputRate;
    if (ratio <= 1.001) return new Float32Array(input);
    const output = [];
    let position = voiceCapture.resamplePosition;
    while (position < input.length) {
      output.push(sampleVoiceAt(input, position, voiceCapture.lastSample));
      position += ratio;
    }
    voiceCapture.resamplePosition = position - input.length;
    voiceCapture.lastSample = input[input.length - 1] || 0;
    return new Float32Array(output);
  }

  function pcm16Base64(samples) {
    const buffer = new ArrayBuffer(samples.length * 2);
    const view = new DataView(buffer);
    for (let i = 0; i < samples.length; i += 1) {
      const clamped = Math.max(-1, Math.min(1, samples[i]));
      view.setInt16(i * 2, clamped < 0 ? clamped * 0x8000 : clamped * 0x7fff, true);
    }
    const bytes = new Uint8Array(buffer);
    let binary = "";
    const step = 0x8000;
    for (let i = 0; i < bytes.length; i += step) {
      binary += String.fromCharCode(...bytes.subarray(i, i + step));
    }
    return btoa(binary);
  }

  async function startVoiceCapture() {
    if (voiceCapture?.stream) return voiceCapture;
    if (!navigator.mediaDevices?.getUserMedia) {
      throw new Error("当前系统 WebView 不支持麦克风采集");
    }
    const AudioContextCtor = window.AudioContext || window.webkitAudioContext;
    if (!AudioContextCtor) throw new Error("当前系统 WebView 不支持音频处理");

    let context;
    try {
      context = new AudioContextCtor({ sampleRate: 24000 });
    } catch (_) {
      context = new AudioContextCtor();
    }
    const stream = await navigator.mediaDevices.getUserMedia({
      audio: {
        echoCancellation: true,
        noiseSuppression: true,
        autoGainControl: true,
        channelCount: 1,
      },
      video: false,
    });
    if (context.state === "suspended") await context.resume();
    const source = context.createMediaStreamSource(stream);
    const processor = context.createScriptProcessor(2048, 1, 1);
    voiceCapture = {
      context,
      stream,
      source,
      processor,
      inputRate: context.sampleRate || 24000,
      targetRate: 24000,
      pending: [],
      resamplePosition: 0,
      lastSample: 0,
    };
    processor.onaudioprocess = (event) => {
      if (!voiceCapture || voiceCapture.processor !== processor) return;
      const input = event.inputBuffer.getChannelData(0);
      const resampled = downsampleVoiceChunk(input, voiceCapture.inputRate, voiceCapture.targetRate);
      if (!voiceAudioReady || voiceMuted || !resampled.length) return;
      voiceCapture.pending.push(...resampled);
      if (voiceCapture.pending.length < 960) return;
      const samples = new Float32Array(voiceCapture.pending.splice(0));
      send("realtimeAppendAudio", {
        data: pcm16Base64(samples),
        sampleRate: voiceCapture.targetRate,
        numChannels: 1,
        samplesPerChannel: samples.length,
      });
    };
    source.connect(processor);
    processor.connect(context.destination);
    return voiceCapture;
  }

  function stopVoiceCapture() {
    if (!voiceCapture) return;
    const active = voiceCapture;
    voiceCapture = null;
    try { active.processor?.disconnect(); } catch (_) {}
    try { active.source?.disconnect(); } catch (_) {}
    try { active.stream?.getTracks().forEach((track) => track.stop()); } catch (_) {}
    try { active.context?.close(); } catch (_) {}
  }

  function stopVoicePlayback() {
    if (!voicePlayback) return;
    const active = voicePlayback;
    voicePlayback = null;
    try { active.context?.close(); } catch (_) {}
  }

  function base64ToBytes(value) {
    const binary = atob(value || "");
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
    return bytes;
  }

  function playVoicePcm(payload) {
    if (!payload?.data) return;
    const AudioContextCtor = window.AudioContext || window.webkitAudioContext;
    if (!AudioContextCtor) return;
    if (!voicePlayback) {
      voicePlayback = { context: new AudioContextCtor(), cursor: 0, sources: [] };
    }
    const playback = voicePlayback;
    const ctx = playback.context;
    if (ctx.state === "suspended") ctx.resume().catch(() => {});
    const bytes = base64ToBytes(payload.data);
    const channels = Math.max(1, Number(payload.numChannels || 1));
    const sampleRate = Math.max(8000, Number(payload.sampleRate || 24000));
    const frames = Math.floor(bytes.length / (2 * channels));
    if (!frames) return;
    const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    const buffer = ctx.createBuffer(channels, frames, sampleRate);
    for (let channel = 0; channel < channels; channel += 1) {
      const output = buffer.getChannelData(channel);
      for (let frame = 0; frame < frames; frame += 1) {
        const offset = (frame * channels + channel) * 2;
        output[frame] = view.getInt16(offset, true) / 32768;
      }
    }
    const source = ctx.createBufferSource();
    source.buffer = buffer;
    source.connect(ctx.destination);
    const startAt = Math.max(ctx.currentTime + 0.025, playback.cursor);
    source.start(startAt);
    playback.cursor = startAt + buffer.duration;
    playback.sources.push(source);
    source.onended = () => {
      playback.sources = playback.sources.filter((item) => item !== source);
    };
    if (playback.sources.length > 80) {
      playback.sources = playback.sources.slice(-40);
    }
  }

  window.__nativeVoiceAudio = (payload) => playVoicePcm(payload);

  window.__nativeDictation = (update) => {
    if (!update) return;
    if (update.error) {
      dictationActive = false;
      toast(update.error, "error");
      render();
      return;
    }
    if (typeof update.text === "string" && dictationActive) {
      composerDraft = `${dictationBase}${update.text}`;
      const input = $("#composer-input");
      if (input) {
        input.value = composerDraft;
        autoResize(input);
      }
    }
    if (update.isFinal || update.isActive === false) {
      dictationActive = false;
      dictationBase = "";
      render();
    }
  };

  function startVoiceInteraction() {
    startVoiceCapture()
      .then(() => send("startVoice"))
      .catch((error) => toast(error?.message || "无法使用麦克风", "error"));
  }

  function stopVoiceInteraction() {
    stopVoiceCapture();
    send("stopVoice");
  }

  function parseLines(text) {
    return text.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
  }

  function parseEnvironment(text) {
    const result = {};
    for (const line of parseLines(text)) {
      const index = line.indexOf("=");
      if (index <= 0) continue;
      const key = line.slice(0, index).trim();
      const value = line.slice(index + 1).trim();
      if (key) result[key] = value;
    }
    return result;
  }

  /* ---------------------------------------------------------------------
   * Codex-native rebuilt sidebar, thread view and composer.
   *
   * These definitions intentionally replace the earlier ChatGPT-web/Codex
   * hybrid renderers. They keep the existing bridge actions and state shape,
   * while the rendered DOM, hierarchy, status presentation and attachments
   * follow the bundled Codex desktop client.
   * ------------------------------------------------------------------- */

  function attachmentTypeLabel(kind) {
    switch (kind) {
      case "image": return "图片";
      case "audio": return "音频";
      case "video": return "视频";
      case "spreadsheet": return "表格";
      case "document": return "文档";
      case "code": return "代码";
      case "markdown": return "Markdown";
      case "site": return "网页";
      case "skill": return "技能";
      case "mention": return "提及";
      default: return "文件";
    }
  }

  function attachmentPreviewSource(item, root = "") {
    if (!item || !item.path) return item?.url || "";
    const absolute = resolveLocalPreviewPath(String(item.path), root);
    const kind = item.kind || previewFileKind(String(item.path));
    if (kind !== "image" && previewFileKind(String(item.path)) !== "image") return "";
    return localPreviewSchemeURL(absolute || String(item.path));
  }

  function renderCodexAttachmentCard(item, options = {}) {
    const root = options.root || state.selectedThread?.cwd || "";
    const rawPath = String(item?.path || "");
    const name = String(item?.name || (rawPath ? rawPath.split("/").pop() : "") || "附件");
    const kind = options.kind || item?.kind || previewFileKind(rawPath || name);
    const previewSrc = attachmentPreviewSource({ ...item, kind }, root);
    const extension = name.includes(".") ? name.split(".").pop().toUpperCase() : attachmentTypeLabel(kind);
    const canPreview = Boolean(rawPath) && options.previewable !== false;
    const icon = previewSrc
      ? `<img src="${escAttr(previewSrc)}" alt="${escAttr(name)}" loading="lazy" />`
      : `<span class="cx-attachment-icon">${previewKindIcon(kind)}</span>`;
    const thumb = canPreview
      ? `<button class="cx-attachment-thumb" data-action="openPreview" data-path="${escAttr(rawPath)}" data-root="${escAttr(root)}" title="打开预览">${icon}</button>`
      : `<span class="cx-attachment-thumb">${icon}</span>`;
    const remove = options.removable
      ? `<button class="cx-attachment-remove" data-action="removeAttachment" data-index="${Number(options.index || 0)}" title="移除附件" aria-label="移除附件">${icons.x}</button>`
      : "";
    return `
      <div class="cx-attachment-card cx-attachment-${escAttr(kind)} ${options.removable ? "removable" : ""}">
        ${thumb}
        <span class="cx-attachment-copy">
          <span class="cx-attachment-name" title="${escAttr(rawPath || name)}">${esc(name)}</span>
          <span class="cx-attachment-meta">${esc(attachmentTypeLabel(kind))} · ${esc(extension)}</span>
        </span>
        ${remove}
      </div>
    `;
  }

  function normalizeTranscriptAttachment(block) {
    const type = String(block?.type || "file");
    if (type === "localImage" || type === "image") {
      return {
        kind: "image",
        name: String(block?.name || block?.path?.split("/").pop() || "图片"),
        path: String(block?.path || ""),
        url: String(block?.url || ""),
      };
    }
    if (type === "localAudio" || type === "audio") {
      return {
        kind: "audio",
        name: String(block?.name || block?.path?.split("/").pop() || "音频"),
        path: String(block?.path || ""),
        url: String(block?.url || ""),
      };
    }
    if (type === "skill") {
      return { kind: "skill", name: String(block?.name || "skill"), path: String(block?.path || "") };
    }
    if (type === "mention") {
      return { kind: "mention", name: `@${block?.name || "mention"}`, path: String(block?.path || "") };
    }
    return {
      kind: previewFileKind(String(block?.path || block?.name || "")),
      name: String(block?.name || block?.path?.split("/").pop() || "附件"),
      path: String(block?.path || ""),
    };
  }

  function renderUserAttachments(blocks) {
    const root = state.selectedThread?.cwd || "";
    const items = (blocks || []).map(normalizeTranscriptAttachment).filter((item) => item.name || item.path);
    if (!items.length) return "";
    return `<div class="message-attachments cx-message-attachments">${items.map((item) => renderCodexAttachmentCard(item, { root })).join("")}</div>`;
  }

  function renderComposerAttachmentCards() {
    if (!composerAttachments.length) return "";
    return `
      <div class="composer-attachments cx-composer-attachments">
        ${composerAttachments.map((item, index) => renderCodexAttachmentCard({
          ...item,
          kind: previewFileKind(item.path || item.name || item.kind || ""),
        }, { index, removable: true, root: "" })).join("")}
      </div>
    `;
  }

  function renderThreadRow(thread, isProjectThread) {
    const selected = state.selectedThreadID === thread.id;
    const runtime = runtimeFor(thread.id);
    const running = Boolean(runtime?.isRunning);
    const unread = isThreadUnread(thread);
    const failed = !running && (runtime?.terminalStatus === "failed" || runtime?.statusText === "执行失败");
    const statusIndicator = running
      ? '<span class="thread-status-indicator running" title="执行中" aria-label="执行中" role="status"><span class="thread-status-spinner" aria-hidden="true"></span></span>'
      : (failed
        ? '<span class="thread-status-indicator failed" title="执行失败" aria-label="执行失败" role="status"></span>'
        : (unread
          ? '<span class="thread-status-indicator unread" title="已完成未读" aria-label="已完成未读" role="status"></span>'
          : ""));
    return `
      <div class="thread-row-wrap cx-thread-row-wrap ${selected ? "selected" : ""} ${unread ? "unread" : ""} ${running ? "status-running" : ""} ${failed ? "status-failed" : ""} ${!running && !failed && unread ? "status-unread" : ""}">
        <button class="thread-row cx-thread-row ${isProjectThread ? "project-thread" : ""} ${selected ? "selected" : ""} ${running ? "running" : ""} ${unread ? "unread" : ""}" data-action="selectThread" data-thread-id="${escAttr(thread.id)}" title="${escAttr(sessionTitle(thread))}" aria-current="${selected ? "true" : "false"}">
          <span class="thread-title">${esc(sessionTitle(thread))}</span>
        </button>
        ${statusIndicator}
        <button class="thread-more-btn cx-thread-more" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" title="会话操作" aria-label="会话操作">${icons.ellipsis}</button>
      </div>
    `;
  }

  function renderSidebar() {
    if (state.connection.isConnecting &&
        !(state.projects || []).length &&
        !(state.threads || []).length) {
      renderSidebarSkeleton();
      return;
    }

    morphHTML($("#sidebar-top"), `
      <div class="sidebar-top-row cx-sidebar-top-row">
        <button class="product-switch cx-product-switch" data-action="newChat" title="Codex">
          <span>Codex</span>
          ${icons.chevronDown}
        </button>
        <div class="sidebar-top-actions cx-sidebar-top-actions">
          <button class="icon-btn cx-top-icon-btn" data-action="openSearch" title="搜索会话" aria-label="搜索会话">${icons.search}</button>
          <button class="icon-btn cx-top-icon-btn" data-action="toggleSidebar" title="切换侧栏" aria-label="切换侧栏">${icons.panel}</button>
        </div>
      </div>
    `);

    morphHTML($("#primary-nav"), `
      <button class="nav-item cx-nav-item ${!nativeRoute && !state.selectedThread ? "active" : ""}" data-action="newChat">
        ${icons.compose}<span class="nav-label">新聊天</span>
      </button>
      <button class="nav-item cx-nav-item ${nativeRoute === "openDot" ? "active" : ""}" data-action="openDot">
        ${icons.dot}<span class="nav-label">Dot</span><span class="nav-shortcut">⌘.</span>
      </button>
      <button class="nav-item cx-nav-item ${nativeRoute === "openLibrary" ? "active" : ""}" data-action="openLibrary">
        ${icons.library}<span class="nav-label">资料空间</span>
      </button>
      <button class="nav-item cx-nav-item ${nativeRoute === "webScheduled" ? "active" : ""}" data-action="webScheduled">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg><span class="nav-label">定时任务</span>
      </button>
      <button class="nav-item cx-nav-item ${nativeRoute === "webPlugins" ? "active" : ""}" data-action="webPlugins">
        ${icons.plugin}<span class="nav-label">插件</span>
      </button>
      <button class="nav-item cx-nav-item ${nativeRoute === "oauthBridge" ? "active" : ""}" data-action="oauthBridge">
        ${icons.oauthBridge}<span class="nav-label">OAuth 桥接</span>
      </button>
      <button class="nav-item cx-nav-item" data-action="openMore">
        ${icons.more}<span class="nav-label">更多</span>
      </button>
    `);

    const projects = orderedProjects();
    const groups = state.threadGroups || [];
    const groupedThreadIDs = new Set();
    const threads = state.threads || [];
    let projectsHtml = `
      <section class="sidebar-section cx-sidebar-section cx-projects-section">
        <div class="section-header cx-section-header">
          <button class="section-title-button cx-section-title" data-action="toggleProjectsSection" aria-expanded="${sidebarProjectCollapsed ? "false" : "true"}">
            <span>项目</span>
            ${sidebarProjectCollapsed ? icons.chevronRight : icons.chevronDown}
          </button>
          <span class="section-spacer"></span>
          <button class="section-action cx-section-action" data-action="createProject" title="新建项目" aria-label="新建项目">${icons.plus}</button>
        </div>
    `;

    if (!sidebarProjectCollapsed) {
      if (!projects.length) {
        projectsHtml += '<div class="empty-sidebar cx-empty-sidebar">暂无项目</div>';
      } else {
        for (const project of projects) {
          const group = groups.find((candidate) => candidate.isProject && candidate.projectID === project.id);
          let projectThreads = group?.threads || [];
          if (!projectThreads.length) {
            projectThreads = threads.filter((thread) => thread.projectId === project.id);
          }
          projectThreads.forEach((thread) => groupedThreadIDs.add(thread.id));
          const pinned = isProjectPinned(project.id);
          projectsHtml += `
            <div class="project-block cx-project-block" data-project-id="${escAttr(project.id)}">
              <div class="project-row cx-project-row ${state.selectedProjectID === project.id ? "selected" : ""}" data-action="selectProject" data-project-id="${escAttr(project.id)}" data-pinned="${pinned ? "1" : "0"}" title="${escAttr(project.primaryRoot || project.roots?.join("\n") || project.name)}" role="button" tabindex="0">
                ${icons.folder}
                <span class="project-name">${esc(project.name)}</span>
                <div class="project-actions cx-project-actions">
                  <button class="project-action project-new-thread cx-row-action" data-action="createThreadInProject" data-project-id="${escAttr(project.id)}" title="在项目中新建会话" aria-label="在项目中新建会话">${icons.compose}</button>
                  <button class="project-action project-more cx-row-action" data-action="openProjectMenu" data-project-id="${escAttr(project.id)}" title="项目操作" aria-label="项目操作">${icons.ellipsis}</button>
                </div>
              </div>
              <div class="project-thread-list cx-project-thread-list">
                ${projectThreads.length ? projectThreads.map((thread) => renderThreadRow(thread, true)).join("") : '<div class="project-empty cx-project-empty">暂无聊天</div>'}
              </div>
            </div>
          `;
        }
      }
    }
    projectsHtml += "</section>";

    const recentThreads = threads.filter((thread) => !groupedThreadIDs.has(thread.id));
    const recentHtml = `
      <section class="sidebar-section cx-sidebar-section cx-recent-section">
        <div class="section-header cx-section-header">
          <button class="section-title-button cx-section-title" data-action="toggleRecentSection" aria-expanded="${sidebarRecentCollapsed ? "false" : "true"}">
            <span>最近</span>
            ${sidebarRecentCollapsed ? icons.chevronRight : icons.chevronDown}
          </button>
          <span class="section-spacer"></span>
          <button class="section-action cx-section-action" data-action="openRecentMenu" title="会话侧边栏选项" aria-label="会话侧边栏选项">${icons.ellipsis}</button>
        </div>
        ${sidebarRecentCollapsed ? "" : (recentThreads.length ? recentThreads.map((thread) => renderThreadRow(thread, false)).join("") : '<div class="empty-sidebar cx-empty-sidebar">暂无会话</div>')}
      </section>
    `;

    morphHTML($("#sidebar-scroll"), `<div class="cx-sidebar-sections">${projectsHtml}${recentHtml}</div>`);

    const accountName = state.auth.name || state.auth.email || (state.auth.isAuthenticated ? "ChatGPT Plus" : "未登录");
    const plan = planLabel();
    const limit = state.rateLimit || {};
    const primaryWindow = limit.primary || null;
    const secondaryWindow = limit.secondary || null;
    const legacyWindow = limit.available ? {
      usedPercent: Number(limit.usedPercent ?? (100 - Number(limit.remainingPercent ?? 100))),
      windowDurationMins: limit.windowDurationMins,
      resetsAt: limit.resetsAt,
    } : null;
    const meter = quotaMeterWindows(limit);
    const remaining = meter.fiveHour ? meter.fiveHourRemaining : (meter.weekly ? meter.weeklyRemaining : Math.max(0, Math.min(100, Number(limit.remainingPercent ?? 100))));
    const weeklyText = limit.available
      ? [
          meter.fiveHour ? `5 小时 · 剩余 ${meter.fiveHourRemaining}%` : "",
          meter.weekly ? `每周 · 剩余 ${meter.weeklyRemaining}%` : "",
        ].filter(Boolean).join("，") || `当前周期 · 剩余 ${remaining}%`
      : (state.auth.isAuthenticated ? (limit.isRefreshing ? "套餐额度 · 读取中" : "套餐额度 · 查看详情") : "");
    const quotaRows = [];
    const pushQuotaRow = (window) => {
      if (!window) return;
      quotaRows.push(`
        <div class="quota-menu-row" data-quota-tooltip="${escAttr(formatResetCountdown(window.resetsAt))}">
          <span>${esc(quotaWindowLabel(window, false))}</span>
          <span>剩余 ${quotaWindowRemaining(window)}%</span>
        </div>
      `);
    };
    if (meter.fiveHour) pushQuotaRow(meter.fiveHour);
    if (meter.weekly && meter.weekly !== meter.fiveHour) pushQuotaRow(meter.weekly);
    if (!quotaRows.length && primaryWindow) pushQuotaRow(primaryWindow);
    if (!quotaRows.length && secondaryWindow) pushQuotaRow(secondaryWindow);
    if (!quotaRows.length) pushQuotaRow(legacyWindow);
    if (limit.available) {
      const creditValue = limit.creditsUnlimited ? "无限" : String(limit.creditsBalance ?? "0");
      quotaRows.push(`
        <div class="quota-menu-row quota-menu-row-wide" data-quota-tooltip="达到套餐使用上限后，你仍可使用额度继续工作。">
          <span>额度</span>
          <span>额度： ${esc(creditValue)}</span>
        </div>
      `);
    }
    if (Number(limit.resetCreditsAvailableCount || 0) > 0) {
      quotaRows.push(`
        <div class="quota-menu-row">
          <span>重置额度</span>
          <span>${Number(limit.resetCreditsAvailableCount)} 个可用</span>
        </div>
      `);
    }
    const quotaAvailable = Boolean(limit.available);
    const quotaHtml = state.auth.isAuthenticated ? `
      <div class="account-quota-wrap ${quotaLocked ? "menu-open" : ""}">
        ${quotaTooltipMarkup(limit)}
        <button class="quota-gauge ${limit.available ? "" : "unavailable"}" data-action="toggleQuotaPopover" title="${escAttr(weeklyText)}" aria-label="${escAttr(weeklyText)}">
          ${quotaGaugeMarkup(limit)}
        </button>
        <div class="quota-menu" role="menu" title="${escAttr(limit.error || "")}">
          <div class="quota-menu-source">额度来源：你的 ${esc(plan)} 套餐</div>
          <div class="quota-menu-divider"></div>
          ${!quotaAvailable && limit.isRefreshing ? `
            <div class="quota-menu-skeleton" aria-label="正在读取额度">
              <div class="quota-menu-row">${skeletonLine("116px", 14)}${skeletonLine("60px", 14)}</div>
              <div class="quota-menu-row">${skeletonLine("88px", 14)}${skeletonLine("60px", 14)}</div>
              <div class="quota-menu-row">${skeletonLine("52px", 14)}${skeletonLine("68px", 14)}</div>
            </div>
          ` : quotaAvailable ? quotaRows.join("") : `
            ${limit.error ? `<div class="quota-menu-unavailable-copy">${esc(quotaUnavailableSummary(limit))}</div>` : ""}
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="${escAttr(quotaUnavailableSummary(limit))}"><span>5 小时用量上限</span><span>不可用</span></div>
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="${escAttr(quotaUnavailableSummary(limit))}"><span>每周限额</span><span>不可用</span></div>
            <div class="quota-menu-row quota-menu-row-muted" data-quota-tooltip="达到套餐使用上限后，你仍可使用额度继续工作。"><span>额度</span><span>额度：0</span></div>
            <button class="quota-manage-link quota-menu-row" role="menuitem" data-action="openChatGPTWebSession">
              <span>连接 ChatGPT 网页会话</span>
            </button>
          `}
          <div class="quota-menu-divider"></div>
          <button class="quota-manage-link quota-menu-row" role="menuitem" data-action="openUsageSettings">
            <span>管理用量</span>
          </button>
        </div>
      </div>
    ` : "";
    morphHTML($("#sidebar-footer"), `
      <div class="account-row cx-account-row">
        <button class="account-identity cx-account-identity ${accountMenu ? "open" : ""}" data-action="toggleAccountMenu" title="账户操作">
          ${currentAvatarMarkup()}
          <div class="account-copy">
            <div class="account-name">${esc(accountName)}</div>
            <div class="account-plan">${esc(plan)}</div>
          </div>
        </button>
        ${quotaHtml}
      </div>
    `);
  }

  function renderHome() {
    return `
      <section class="home-view cx-home-view">
        <div class="home-hero cx-home-hero">
          <div class="hero-mark cx-home-mark">${icons.hero}</div>
          <div class="hero-title cx-home-title">和 Codex 一起工作</div>
        </div>
        <div class="composer-area cx-home-composer">${renderComposer(false)}</div>
      </section>
    `;
  }

  function renderUserTranscriptItem(item) {
    const content = Array.isArray(item?.content) ? item.content : [];
    const text = content
      .filter((block) => block?.type === "text")
      .map((block) => String(block.text || ""))
      .join("\n")
      .trim();
    const attachments = content.filter((block) => block?.type && block.type !== "text");
    const attachmentHtml = renderUserAttachments(attachments);
    const timestamp = transcriptItemTimestamp(item);
    return `
      <div class="message-row user transcript-message transcript-user cx-message-row cx-user">
        <div class="codex-user-stack cx-user-stack">
          <div class="message-bubble cx-user-bubble">
            ${item?._optimistic ? '<div class="message-pending">发送中…</div>' : ""}
            ${attachmentHtml}
            ${text ? `<div class="markdown-body">${renderMarkdown(text, { visualizations: false })}</div>` : ""}
          </div>
          ${renderCodexMessageActions(text, timestamp, "user")}
        </div>
      </div>
    `;
  }

  function renderAgentTranscriptItem(item) {
    const text = String(item?.text || "");
    const streaming = Boolean(item?._streaming);
    if (!text && !streaming) return "";
    const timestamp = transcriptItemTimestamp(item);
    const isCommentary = item?.phase === "commentary";
    return `
      <div class="message-row assistant transcript-message transcript-agent cx-message-row cx-assistant ${isCommentary ? "commentary" : "final-answer"}">
        <div class="message-bubble cx-assistant-bubble">
          ${text
            ? `<div class="markdown-body" data-markdown-render="codex-native">${renderMarkdown(text, { visualizations: true })}</div>`
            : '<div class="agent-stream-placeholder"><span class="spinner mini-spinner"></span><span>正在生成…</span></div>'}
          ${!isCommentary && text ? renderCodexMessageActions(text, timestamp, "assistant") : ""}
        </div>
      </div>
    `;
  }

  function renderLiveWorkStatus(runtime) {
    const startedAtMs = Number(runtime?.turnStartedAtMs || 0);
    const elapsed = startedAtMs > 0 ? Math.max(0, Date.now() - startedAtMs) : 0;
    const liveAttrs = startedAtMs > 0
      ? ` data-live-start-ms="${startedAtMs}" data-live-status="working"`
      : "";
    return `
      <div class="cx-live-work-status" role="status" aria-live="polite">
        <span class="spinner mini-spinner" aria-hidden="true"></span>
        <span class="cx-live-duration"${liveAttrs}>${esc(turnActivityLabel("working", elapsed))}</span>
      </div>
    `;
  }

  function turnActivityFacts(items) {
    let commands = 0;
    let searches = 0;
    let mcpCalls = 0;
    let images = 0;
    let agents = 0;
    let compactions = 0;
    const files = new Set();
    for (const item of items) {
      if (!item?.type) continue;
      if (item.type === "commandExecution") commands += 1;
      else if (item.type === "webSearch" || item.type === "webFetch") searches += 1;
      else if (item.type === "mcpToolCall" || item.type === "dynamicToolCall") mcpCalls += 1;
      else if (item.type === "imageView" || item.type === "imageGeneration") images += 1;
      else if (item.type === "collabAgentToolCall" || item.type === "subAgentActivity") agents += 1;
      else if (item.type === "contextCompaction") compactions += 1;
      else if (item.type === "fileChange" && Array.isArray(item.changes)) {
        for (const change of item.changes) {
          const path = String(change?.path || change?.movePath || "");
          if (path) files.add(path);
        }
      }
    }
    const parts = [];
    if (commands) parts.push(`${commands} 条命令`);
    if (files.size) parts.push(`${files.size} 个文件`);
    if (searches) parts.push(`${searches} 次搜索`);
    if (mcpCalls) parts.push(`${mcpCalls} 次工具调用`);
    if (images) parts.push(`${images} 张图像`);
    if (agents) parts.push(`${agents} 个智能体节点`);
    if (compactions) parts.push(`${compactions} 次上下文压缩`);
    return parts;
  }

  function renderTurnActivityGroup(items, runtime, options = {}) {
    if (!items.length) return "";
    const turnStatus = items.find((item) => item?._turnStatus)?._turnStatus || "";
    const status = turnActivityState(items, turnStatus, runtime);
    const elapsed = turnActivityDuration(items, status === "working", runtime);
    const label = turnActivityLabel(status, elapsed);
    const startedAtMs = turnActivityStart(items, runtime);
    const turnId = items.find((item) => item?._turnId || item?.turnId)?._turnId ||
      items.find((item) => item?.turnId)?.turnId || "";
    const activityKey = options.key || `${state.selectedThreadID || "thread"}:${turnId || items[0]?.id || "activity"}`;
    const preference = activityDisclosurePrefs.get(activityKey);
    const defaultOpen = status === "working";
    const open = preference === undefined ? defaultOpen : Boolean(preference);
    const liveAttrs = status === "working" && startedAtMs > 0
      ? ` data-live-start-ms="${startedAtMs}" data-live-status="working"`
      : "";
    const marker = status === "working"
      ? '<span class="spinner mini-spinner"></span>'
      : (status === "failed"
        ? `<span class="activity-marker failed">${icons.x}</span>`
        : (status === "stopped"
          ? '<span class="activity-marker stopped">■</span>'
          : `<span class="activity-marker completed">${icons.codexMark}</span>`));
    const details = items.map(renderTranscriptItem).filter(Boolean).join("");
    return `
      <div class="transcript-cell codex-turn-activity cx-work-group status-${escAttr(status)}">
        <details class="codex-turn-activity-disclosure cx-work-disclosure" data-activity-key="${escAttr(activityKey)}" ${open ? "open" : ""}>
          <summary class="codex-turn-activity-summary cx-work-summary">
            <span class="codex-turn-activity-marker">${marker}</span>
            <span class="codex-turn-activity-label ${status === "working" ? "cx-live-duration" : ""}"${liveAttrs}>${esc(label)}</span>
            <span class="codex-turn-activity-chevron">${icons.chevronRight}</span>
          </summary>
          <div class="codex-turn-activity-items cx-work-items">${details}</div>
        </details>
      </div>
    `;
  }

  function renderTranscript(transcript) {
    turnChangeRegistry.clear();
    const runtime = currentSelectedRuntime();
    const buckets = [];
    let current = null;
    transcript.forEach((item, index) => {
      if (!item || !item.type) return;
      if (item.type === "userMessage") {
        current = { user: item, items: [], key: `turn-${index}` };
        buckets.push(current);
        return;
      }
      if (!current) {
        current = { user: null, items: [], key: `turn-${index}` };
        buckets.push(current);
      }
      current.items.push(item);
    });

    let output = "";
    for (const bucket of buckets) {
      if (bucket.user) {
        const userHtml = renderUserTranscriptItem(bucket.user);
        if (userHtml) output += userHtml;
      }
      const validItems = bucket.items.filter((item) => item && item.type);
      const turnID = validItems.find((item) => item?._turnId || item?.turnId)?._turnId ||
        validItems.find((item) => item?.turnId)?.turnId || "";
      const turnKey = turnID || bucket.key;
      const hasFinalReply = validItems.some((item) =>
        item.type === "agentMessage" && item.phase !== "commentary"
      );
      const workItems = [];
      const visibleItems = [];
      const fileChanges = [];
      for (const item of validItems) {
        if (item.type === "notice") {
          visibleItems.push(item);
          continue;
        }
        if (item.type === "agentMessage") {
          if (item.phase === "commentary" && hasFinalReply) {
            workItems.push(item);
          } else {
            visibleItems.push(item);
          }
          continue;
        }
        if (isCodexWorkItem(item)) {
          if (item.type === "fileChange") {
            fileChanges.push(item);
          } else {
            workItems.push(item);
          }
          continue;
        }
        visibleItems.push(item);
      }
      if (workItems.length) {
        output += renderTurnActivityGroup(workItems, runtime, {
          key: `${state.selectedThreadID || "thread"}:${turnKey}:activity`,
        });
      }
      if (fileChanges.length) {
        const changesCard = renderTurnChangesCard(fileChanges, turnKey);
        if (changesCard) output += changesCard;
      }
      for (const item of visibleItems) {
        const html = renderTranscriptItem(item);
        if (html) output += html;
      }
    }
    return output;
  }

  function renderConversation() {
    const thread = state.selectedThread;
    const busy = state.connection.isBusy;
    const runtime = runtimeFor(thread.id);
    const ready = state.connection.isActiveThreadReady;
    const loading = state.connection.isLoadingThread;
    const messages = state.messages || [];
    const transcript = Array.isArray(state.transcript) ? state.transcript : [];

    let body = "";
    if (loading) {
      body = renderMessageSkeletonRows();
    } else if (!transcript.length && !messages.length && !busy) {
      body = `
        <div class="messages-empty cx-messages-empty">
          ${icons.codexMark}
          <span>${ready ? "当前会话还没有消息" : "正在准备本地会话…"}</span>
        </div>
      `;
    } else if (transcript.length) {
      body = renderTranscript(transcript);
      if (busy && !body.includes("cx-work-group status-working")) {
        body += renderLiveWorkStatus(runtime);
      }
    } else {
      body = messages.map((message) => {
        const roleClass = message.role === "user" ? "user" : "assistant";
        const copyId = message.role === "assistant" ? registerCopyText(message.text || "") : "";
        return `
          <div class="message-row ${roleClass} transcript-message cx-message-row cx-${roleClass === "user" ? "user" : "assistant"}">
            <div class="message-bubble cx-${roleClass === "user" ? "user-bubble" : "assistant-bubble"}">
              ${copyId ? `<div class="assistant-message-actions"><button class="message-copy-btn" data-action="copyText" data-copy-id="${escAttr(copyId)}" title="复制回复">${icons.copy}</button></div>` : ""}
              <div class="markdown-body" data-markdown-render="codex-native">${renderMarkdown(message.text || "", { visualizations: message.role === "assistant" })}</div>
            </div>
          </div>
        `;
      }).join("");
      if (busy) body += renderLiveWorkStatus(runtime);
    }

    return `
      <section class="conversation-view cx-conversation-view" data-render-mode="codex-native">
        <header class="conversation-header cx-conversation-header">
          <div class="conversation-header-top cx-conversation-header-top">
            <button class="conversation-title-button cx-conversation-title-button" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" data-header="1" title="会话操作">
              <span class="conversation-title">${esc(sessionTitle(thread))}</span>
              ${icons.chevronDown}
            </button>
            <span class="conversation-header-spacer"></span>
            <button class="conversation-header-action cx-header-action ${summaryPanelOpen ? "active" : ""}" data-action="toggleSummaryPanel" title="${summaryPanelOpen ? "收起摘要" : "展开摘要"}" aria-label="${summaryPanelOpen ? "收起摘要" : "展开摘要"}">${icons.panelRight}</button>
            <button class="conversation-header-action cx-header-action" data-action="openThreadMenu" data-thread-id="${escAttr(thread.id)}" data-header="1" title="会话操作" aria-label="会话操作">${icons.ellipsis}</button>
          </div>
        </header>
        <div class="conversation-body cx-conversation-body">
          <div class="conversation-main cx-conversation-main">
            <div class="messages-scroll cx-messages-scroll">
              <div class="messages-inner transcript-mode artifact-mode cx-messages-inner">${body}</div>
            </div>
            <div class="conversation-composer cx-conversation-composer">${loading ? renderComposerSkeleton(false) : renderComposer(true)}</div>
          </div>
          ${renderRightPanel(runtime, thread)}
        </div>
      </section>
    `;
  }

  function renderComposer(isConversation) {
    const showEnvironmentBar = !isConversation;
    const ready = state.connection.isActiveThreadReady;
    const busy = state.connection.isBusy;
    const disabled = isConversation && !ready;
    const activeThreadID = isConversation ? (state.selectedThreadID || state.selectedThread?.id || "") : "";
    const activeRuntime = isConversation ? runtimeFor(activeThreadID) : null;
    const running = isConversation && Boolean(busy || activeRuntime?.isRunning);
    const selectedProject = (state.projects || []).find((project) => project.id === state.selectedProjectID)
      || (state.projects || []).find((project) => project.id === state.selectedThread?.projectId);
    const projectName = selectedProject?.name || "本地工作区";
    const speedLabel = activeModelSpeedLabel();
    const permissionLabel = state.permission.label || "请求批准";
    const voicePresented = Boolean(state.voice.isPresented);
    const placeholder = disabled
      ? "正在准备本地会话…"
      : (busy ? "继续输入并加入队列…" : "和 Codex 一起工作");
    const hasComposerContent = Boolean(composerDraft.trim() || composerAttachments.length);
    const primaryDisabled = disabled && hasComposerContent;
    const attachments = renderComposerAttachmentCards();
    const primaryAction = running
      ? `<button class="send-btn cx-send-btn cx-stop-btn" data-action="interruptTurn" data-thread-id="${escAttr(activeThreadID)}" title="停止任务" aria-label="停止任务" type="button"><span class="cx-stop-square" aria-hidden="true"></span></button>`
      : (hasComposerContent
        ? `<button class="send-btn cx-send-btn" data-action="sendPrompt" title="发送" aria-label="发送" ${primaryDisabled ? "disabled" : ""} type="button">${icons.send}</button>`
        : `<button class="send-btn voice-primary-btn cx-voice-btn ${voicePresented ? "active" : ""}" data-action="toggleVoice" title="${voicePresented ? "结束语音对话" : "开始语音对话"}" aria-label="${voicePresented ? "结束语音对话" : "开始语音对话"}" ${isConversation && (!ready || running) ? "disabled" : ""} type="button">${voicePresented ? '<span class="voice-stop-square light"></span>' : icons.waveform}</button>`);
    return `
      <div class="composer-stack cx-composer-stack ${showEnvironmentBar ? "new-chat-composer" : "conversation-composer-stack"}">
        <div id="slash-menu-root">${shortcutMenuHtml()}</div>
        ${renderQueuedMessages()}
        ${showEnvironmentBar ? `
          <div class="environment-bar codex-environment-bar new-chat-environment-bar cx-environment-bar">
            <button class="env-btn env-location-btn cx-env-btn ${envMenu?.kind === "location" ? "active" : ""}" data-action="openEnvMenu" data-env-menu="location" title="位置 ⌥⌘E" aria-haspopup="menu" aria-expanded="${envMenu?.kind === "location" ? "true" : "false"}">
              ${icons.computer}<span>此计算机</span>
              <span class="env-location-tooltip" role="tooltip"><span>位置</span><kbd>⌥⌘E</kbd></span>
            </button>
            <button class="env-btn env-project-btn cx-env-btn ${selectedProject ? "has-project" : ""} ${envMenu?.kind === "project" ? "active" : ""}" data-action="openEnvMenu" data-env-menu="project" title="选择项目" aria-haspopup="menu" aria-expanded="${envMenu?.kind === "project" ? "true" : "false"}">
              ${icons.folder}<span>${esc(selectedProject ? projectName : "不在项目中工作")}</span>
            </button>
          </div>
        ` : ""}
        <div class="composer-shell cx-composer-shell">
          <div class="composer-card cx-composer-card">
            ${attachments}
            <textarea id="composer-input" class="composer-input cx-composer-input" placeholder="${escAttr(placeholder)}" ${disabled ? "disabled" : ""}></textarea>
            <div class="composer-actions cx-composer-actions">
              <div class="composer-left cx-composer-left">
                <button class="composer-icon-btn cx-composer-icon-btn" data-action="chooseAttachments" title="添加附件" aria-label="添加附件">${icons.plus}</button>
                <button class="permission-btn cx-permission-btn mode-${escAttr(state.permission.mode || "ask")}" data-action="openPermissionMenu" title="${escAttr(state.permission.description || "权限模式")}"><span class="cx-permission-dot"></span><span>${esc(permissionLabel)}</span></button>
              </div>
              <div class="composer-right cx-composer-right">
                <button class="model-speed-pill cx-model-speed-pill" data-action="openModelDial" aria-label="选择推理强度">
                  <span class="model-speed-text">${esc(speedLabel)}</span>
                  <span class="model-speed-tooltip">选择推理强度 <kbd>⌃⇧M</kbd></span>
                </button>
                <button class="composer-icon-btn dictation-btn cx-composer-icon-btn ${dictationActive ? "active" : ""}" data-action="toggleDictation" title="${dictationActive ? "停止语音输入" : "语音输入"}" aria-label="${dictationActive ? "停止语音输入" : "语音输入"}">${icons.mic}</button>
                ${primaryAction}
              </div>
            </div>
          </div>
        </div>
      </div>
    `;
  }

  document.addEventListener("click", (event) => {
    const disclosureSummary = event.target.closest?.("summary");
    const disclosure = disclosureSummary?.parentElement;
    if (disclosure instanceof HTMLDetailsElement) {
      disclosure.dataset.userToggled = "1";
      const activityKey = disclosure.dataset.activityKey || "";
      queueMicrotask(() => {
        if (activityKey && disclosure.isConnected) {
          activityDisclosurePrefs.set(activityKey, disclosure.open);
        }
      });
    }
    const target = event.target.closest("[data-action]");
    if (!target) {
      if (projectMenu || recentMenu || modelMenu || permissionMenu || envMenu || accountMenu || threadMenu || messageMenu) {
        projectMenu = null;
        recentMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        accountMenu = null;
        threadMenu = null;
        messageMenu = null;
        renderPopover();
      }
      if (quotaLocked) {
        quotaLocked = false;
        renderSidebar();
      }
      return;
    }
    const action = target.dataset.action;
    const keepAccountMenu = ["toggleAccountMenu", "toggleAccountList", "toggleAccountHelp", "addAccount", "switchAccount"].includes(action);
    if (!keepAccountMenu && accountMenu) {
      accountMenu = null;
      renderPopover();
    }
    if (action !== "openThreadMenu" && threadMenu) {
      threadMenu = null;
      renderPopover();
    }
    if (action !== "openMessageMenu" && messageMenu) {
      messageMenu = null;
      renderPopover();
    }
    if (action !== "openRecentMenu" && recentMenu) {
      recentMenu = null;
      renderPopover();
    }
    if (quotaLocked && !["toggleQuotaPopover", "refreshRateLimits"].includes(action)) {
      quotaLocked = false;
      renderSidebar();
    }
    const nativeRouteActions = new Set([
      "openDot", "openLibrary", "openChatGPTWebSession", "webScheduled", "webPlugins", "toggleSidebar",
      "refreshDot", "openDotWeb", "sendDotMessage", "refreshNativeRoute", "toggleNativeScheduledForm",
      "toggleScheduledTask", "deleteScheduledTask", "installWebPlugin", "uninstallWebPlugin",
    ]);
    if (nativeRoute && !nativeRouteActions.has(action) && !action.startsWith("oauthBridge")) {
      closeNativeRoute();
    }
    const projectId = target.dataset.projectId || "";
    const threadId = target.dataset.threadId || "";
    const path = target.dataset.path || "";

    switch (action) {
      case "signIn": send("signIn"); break;
      case "openMessageMenu": {
        const rect = target.getBoundingClientRect();
        messageMenu = {
          copyId: target.dataset.copyId || "",
          x: Math.max(8, Math.min(window.innerWidth - 228, rect.right - 200)),
          y: Math.min(window.innerHeight - 210, rect.bottom + 6),
        };
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "messageFeedback": {
        messageMenu = null;
        renderPopover();
        toast(target.dataset.rating === "up" ? "已标记为有帮助" : "已记录反馈", "ok");
        break;
      }
      case "openTurnDiff": {
        const entry = turnChangeRegistry.get(target.dataset.turnKey || "");
        if (!entry) break;
        diffModal = entry;
        renderModal();
        break;
      }
      case "closeDiffModal":
        diffModal = null;
        renderModal();
        break;
      case "reauthorize": send("reauthorize"); break;
      case "cancelSignIn": send("cancelSignIn"); break;
      case "signOut": send("signOut"); localModal = null; renderModal(); break;
      case "refreshThreads": send("refreshThreads"); break;
      case "refreshProjects": send("refreshProjects"); break;
      case "selectSlashCommand": {
        const command = SLASH_COMMANDS.find((item) => item.name === (target.dataset.name || ""));
        if (!command) break;
        if (command.requiresArgs) {
          composerDraft = `/${command.name} `;
          slashMenuDismissed = true;
          const input = $("#composer-input");
          if (input) {
            input.value = composerDraft;
            input.focus();
            autoResize(input);
          }
          updateSlashMenu();
        } else {
          executeSlashCommand(`/${command.name}`);
        }
        break;
      }
      case "selectMentionItem": {
        const index = Number(target.dataset.index);
        if (Number.isInteger(index) && index >= 0 && index < mentionItemsCache.length) {
          applyMentionItem(mentionItemsCache[index]);
        }
        break;
      }
      case "copyText": {
        const text = copyRegistry.get(target.dataset.copyId || "");
        if (text === undefined) {
          toast("没有可复制的内容", "error");
          break;
        }
        send("copyText", { text });
        target.classList.add("copied");
        target.innerHTML = icons.check;
        setTimeout(() => {
          if (target.isConnected) {
            target.classList.remove("copied");
            target.innerHTML = icons.copy;
          }
        }, 1200);
        toast("已复制到剪贴板", "ok");
        break;
      }
      case "openExternalURL":
        if (target.dataset.url) send("openExternalURL", { url: target.dataset.url });
        break;
      case "openUrlPreview": {
        const url = String(target.dataset.url || "").trim();
        if (!/^https?:\/\//i.test(url)) break;
        let parsed;
        try { parsed = new URL(url); } catch (_) { break; }
        const label = `${parsed.host}${parsed.pathname === "/" ? "" : parsed.pathname}${parsed.search}`.replace(/\/$/, "");
        previewPanel = {
          loading: false,
          error: "",
          path: url,
          url,
          root: "",
          title: label || parsed.host,
          kind: "site",
          previewUrl: url,
          extension: "url",
        };
        summaryPanelOpen = true;
        persistSummaryPanelOpen();
        render();
        event.stopPropagation();
        break;
      }
      case "toggleTranscriptDetails":
        transcriptDetailsExpanded = !transcriptDetailsExpanded;
        render();
        break;
      case "openVisualization": {
        const request = visualizationRegistry.get(target.dataset.vizId || "");
        if (!request?.file) {
          toast("找不到对应的可视化文件", "error");
          break;
        }
        send("openVisualization", {
          threadId: request.threadId || state.selectedThreadID || "",
          file: request.file,
        });
        break;
      }
      case "closeVisualization":
        visualizationModal = null;
        renderModal();
        break;
      case "openVisualizationExternal":
        if (visualizationModal?.viewerPath) {
          send("openPath", { path: visualizationModal.viewerPath });
        }
        break;
      case "openPreview": {
        const path = target.dataset.path || "";
        if (!path) break;
        const root = target.dataset.root || state.selectedThread?.cwd || "";
        previewPanel = {
          loading: true,
          error: "",
          path,
          root,
          title: path.split("/").filter(Boolean).pop() || "预览",
          kind: previewFileKind(path),
        };
        summaryPanelOpen = true;
        persistSummaryPanelOpen();
        send("openPreview", { path, root });
        render();
        event.stopPropagation();
        break;
      }
      case "closePreview":
        previewPanel = null;
        render();
        break;
      case "revealPath":
        if (path) send("revealPath", { path, root: target.dataset.root || state.selectedThread?.cwd || "" });
        break;
      case "copyPath":
        if (path) {
          send("copyPath", { path, root: target.dataset.root || state.selectedThread?.cwd || "" });
          toast("已复制路径", "ok");
        }
        break;
      case "refreshConversationSummary":
        send("refreshConversationSummary", { threadId: threadId || state.selectedThreadID || "" });
        break;
      case "toggleSummaryPanel":
        summaryPanelOpen = !summaryPanelOpen;
        persistSummaryPanelOpen();
        render();
        break;
      case "toggleSummarySources":
        summaryShowAllSources = !summaryShowAllSources;
        render();
        break;
      case "setRenderMode": {
        const mode = target.dataset.mode === "terminal" ? "terminal" : "artifact";
        conversationRenderMode = mode;
        try { localStorage.setItem("local.chatgpt.plus.render-mode", mode); } catch (_) {}
        render();
        break;
      }
      case "toggleTaskNode": {
        const key = target.dataset.nodeKey || "";
        if (!key) break;
        if (expandedTaskNodes.has(key)) expandedTaskNodes.delete(key);
        else expandedTaskNodes.add(key);
        render();
        break;
      }
      case "toggleTaskSection":
        taskSectionOpen = !taskSectionOpen;
        try { localStorage.setItem("local.chatgpt.plus.task-section-open", taskSectionOpen ? "1" : "0"); } catch (_) {}
        render();
        break;
      case "toggleProjectsSection":
        sidebarProjectCollapsed = !sidebarProjectCollapsed;
        try { localStorage.setItem("local.chatgpt.plus.sidebar-projects-collapsed", sidebarProjectCollapsed ? "1" : "0"); } catch (_) {}
        renderSidebar();
        break;
      case "toggleRecentSection":
        sidebarRecentCollapsed = !sidebarRecentCollapsed;
        try { localStorage.setItem("local.chatgpt.plus.sidebar-recent-collapsed", sidebarRecentCollapsed ? "1" : "0"); } catch (_) {}
        renderSidebar();
        break;
      case "openRecentMenu": {
        const rect = target.getBoundingClientRect();
        recentMenu = { x: Math.max(8, rect.right - 224), y: rect.bottom + 4 };
        threadMenu = null;
        projectMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        accountMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "createProject":
      case "openCreateProjectModal":
        projectModal = { mode: "create", projectId: null, name: "", roots: [] };
        projectMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        localModal = null;
        renderModal();
        renderPopover();
        break;
      case "createThread": send("createThread"); break;
      case "createThreadInProject":
        send("createThreadInProject", { projectId });
        break;
      case "newChat":
        if (state.voice.isPresented) stopVoiceCapture();
        if (dictationActive) { dictationActive = false; dictationBase = ""; send("stopDictation"); }
        composerDraft = "";
        composerAttachments = [];
        projectMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        recentMenu = null;
        previewPanel = null;
        mentionContext = null;
        mentionSearchQuery = null;
        mentionMenuDismissed = false;
        localModal = null;
        send("newChat");
        break;
      case "openThreadMenu": {
        const rect = target.getBoundingClientRect();
        threadMenu = target.dataset.header === "1"
          ? { id: threadId, x: Math.max(8, Math.min(window.innerWidth - 248, rect.left)), y: rect.bottom + 6, header: true }
          : { id: threadId, x: Math.max(8, rect.left - 150), y: rect.bottom + 4, header: false };
        projectMenu = null;
        recentMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        accountMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "openRenameThread": {
        const thread = [...(state.threads || []), ...(state.archivedThreads || [])].find((item) => item.id === threadId);
        if (!thread) break;
        renameThreadId = thread.id;
        renameThreadName = thread.title || "";
        threadMenu = null;
        localModal = "renameThread";
        renderPopover();
        renderModal();
        requestAnimationFrame(() => document.querySelector("#thread-rename-input")?.focus());
        break;
      }
      case "submitRenameThread": {
        const input = document.querySelector("#thread-rename-input");
        const name = String(input?.value || renameThreadName || "").trim();
        if (!name) {
          toast("会话名称不能为空", "error");
          break;
        }
        send("renameThread", { threadId: target.dataset.threadId || renameThreadId || "", name });
        break;
      }
      case "forkThread":
        send("forkThread", { threadId });
        break;
      case "deleteThread":
        deleteThreadId = threadId;
        threadMenu = null;
        localModal = "deleteThread";
        renderPopover();
        renderModal();
        break;
      case "confirmDeleteThread":
        send("deleteThreadConfirmed", { threadId: target.dataset.threadId || deleteThreadId || "" });
        break;
      case "selectProject":
        send("selectProject", { projectId });
        break;
      case "openProjectMenu": {
        const rect = target.getBoundingClientRect();
        projectMenu = { id: projectId, x: rect.left - 148, y: rect.bottom + 4 };
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "editProject":
      case "addRootToProject": {
        const project = state.projects.find((item) => item.id === projectId);
        if (project) {
          projectModal = {
            mode: "edit",
            projectId: project.id,
            name: project.name || "",
            roots: [...(project.roots || [])],
          };
          projectMenu = null;
          renderPopover();
          renderModal();
        }
        break;
      }
      case "toggleProjectPinned":
        projectMenu = null;
        renderPopover();
        send("toggleProjectPinned", { projectId });
        break;
      case "setPrimaryRoot": projectMenu = null; send("setPrimaryRoot", { projectId, path }); renderPopover(); break;
      case "deleteProject":
        projectMenu = null;
        deleteProjectId = projectId;
        localModal = "deleteProject";
        renderPopover();
        renderModal();
        break;
      case "confirmDeleteProject":
        localModal = null;
        deleteProjectId = "";
        send("deleteProjectConfirmed", { projectId });
        renderModal();
        break;
      case "closeProjectModal":
        projectModal = null;
        renderModal();
        break;
      case "chooseProjectFolders":
        send("chooseProjectFolders");
        break;
      case "removeProjectFolder": {
        if (!projectModal) break;
        const index = Number(target.dataset.index);
        if (Number.isInteger(index) && index >= 0) {
          projectModal.roots.splice(index, 1);
          renderModal();
        }
        break;
      }
      case "setProjectFolderPrimary": {
        if (!projectModal) break;
        const index = Number(target.dataset.index);
        if (Number.isInteger(index) && index > 0 && index < projectModal.roots.length) {
          const [selected] = projectModal.roots.splice(index, 1);
          projectModal.roots.unshift(selected);
          renderModal();
        }
        break;
      }
      case "submitProjectModal": {
        if (!projectModal) break;
        const input = $("#project-name-input");
        if (input) projectModal.name = input.value;
        const name = projectModal.name.trim();
        const roots = [...new Set((projectModal.roots || []).map((item) => String(item).replace(/\/+$/, "")).filter(Boolean))];
        if (!name) {
          toast("请输入项目名称", "error");
          break;
        }
        if (!roots.length) {
          toast("请至少添加一个源文件夹", "error");
          break;
        }
        if (projectModal.mode === "edit") {
          send("updateProjectWithData", { projectId: projectModal.projectId, name, roots });
        } else {
          send("createProjectWithData", { name, roots });
        }
        break;
      }
      case "openEnvMenu": {
        const rect = target.getBoundingClientRect();
        const kind = target.dataset.envMenu === "location" ? "location" : "project";
        envMenu = envMenu?.kind === kind ? null : { kind, left: rect.left, bottom: window.innerHeight - rect.top + 6 };
        permissionMenu = null;
        projectMenu = null;
        modelMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "selectEnvLocation":
        envMenu = null;
        renderPopover();
        break;
      case "selectEnvProject":
        envMenu = null;
        renderPopover();
        send(projectId ? "selectProject" : "clearSelectedProject", { projectId });
        break;
      case "openPermissionMenu": {
        const rect = target.getBoundingClientRect();
        permissionMenu = { left: rect.left, bottom: window.innerHeight - rect.top + 6 };
        envMenu = null;
        projectMenu = null;
        modelMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "selectPermission":
        {
          const nextMode = target.dataset.mode || "ask";
          permissionMenu = null;
          renderPopover();
          if (nextMode === "full-access" && state.permission.mode !== "full-access") {
            permissionConfirmOpen = true;
            renderModal();
          } else {
            send("selectPermission", { mode: nextMode });
          }
        }
        break;
      case "cancelFullAccessConfirm":
        permissionConfirmOpen = false;
        renderModal();
        break;
      case "confirmFullAccess":
        permissionConfirmOpen = false;
        send("selectPermission", { mode: "full-access" });
        renderModal();
        break;
      case "markThreadUnread":
        if (threadId) send("markThreadUnread", { threadId });
        break;
      case "markThreadRead":
        if (threadId) send("markThreadRead", { threadId });
        break;
      case "clearAllUnreads":
        send("clearAllUnreads");
        break;
      case "selectThread":
        projectMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        recentMenu = null;
        localModal = null;
        previewPanel = null;
        mentionContext = null;
        mentionSearchQuery = null;
        mentionMenuDismissed = false;
        composerAttachments = [];
        if (dictationActive) { dictationActive = false; dictationBase = ""; send("stopDictation"); }
        send("selectThread", { threadId });
        renderModal();
        break;
      case "openPath":
        send("openPath", { path });
        break;
      case "sendPrompt":
        submitComposer();
        break;
      case "chooseAttachments": send("chooseAttachments"); break;
      case "removeAttachment": {
        const index = Number(target.dataset.index);
        if (Number.isInteger(index) && index >= 0 && index < composerAttachments.length) {
          composerAttachments.splice(index, 1);
          render();
        }
        break;
      }
      case "openModelDial":
      case "toggleModelMenu": {
        if (modelMenu && action !== "toggleModelMenu") {
          modelMenu = null;
          renderPopover();
          break;
        }
        const rect = target.getBoundingClientRect();
        modelMenu = {
          left: rect.left,
          width: rect.width,
          bottom: window.innerHeight - rect.top + 6,
          stage: "dial",
          legacyOpen: false,
        };
        projectMenu = null;
        permissionMenu = null;
        envMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      }
      case "openFullModelPicker":
        if (modelMenu) {
          modelMenu = Object.assign({}, modelMenu, { stage: "picker", legacyOpen: false });
          renderPopover();
        }
        break;
      case "showLegacyModels":
        if (modelMenu && modelMenu.stage === "picker") {
          modelMenu = Object.assign({}, modelMenu, { legacyOpen: true });
          renderPopover();
        }
        break;
      case "selectModel":
        send("selectModel", { slug: target.dataset.slug || "" });
        modelMenu = null;
        renderPopover();
        break;
      case "selectDefaultModel":
        send("selectDefaultModel");
        modelMenu = null;
        renderPopover();
        break;
      case "selectReasoningEffort":
        send("selectReasoningEffort", { effort: target.dataset.effort || "" });
        renderPopover();
        break;
      case "selectServiceTier":
        send("selectServiceTier", { tier: target.dataset.tier || "" });
        modelMenu = null;
        renderPopover();
        break;
      case "refreshModels":
        modelMenu = null;
        renderPopover();
        send("refreshModels");
        break;
      case "refreshModelProviders": send("refreshModelProviders"); break;
      case "setDefaultModelProvider":
        send("setDefaultModelProvider", { providerId: target.dataset.providerId || "" });
        break;
      case "detectExternalAgentConfig":
        externalAgentSelections = new Set();
        send("detectExternalAgentConfig");
        break;
      case "importExternalAgentConfig": {
        const indices = Array.from(externalAgentSelections).sort((a, b) => a - b);
        if (!indices.length) {
          toast("请至少选择一项要导入的配置", "error");
          break;
        }
        send("importExternalAgentConfig", { indices });
        break;
      }
      case "selectAllExternalAgentItems": {
        const items = state.externalAgent?.items || [];
        externalAgentSelections = externalAgentSelections.size === items.length
          ? new Set()
          : new Set(items.map((_, index) => index));
        renderModal();
        break;
      }
      case "startReview": {
        const type = target.dataset.reviewType || "";
        let payload = null;
        let label = "代码审查";
        if (type === "uncommittedChanges") {
          payload = { type: "uncommittedChanges" };
          label = "审查未提交更改";
        } else if (type === "baseBranch") {
          const branch = String(document.querySelector("#review-base-branch-input")?.value || "").trim();
          if (!branch) { toast("请输入基准分支名称", "error"); break; }
          payload = { type: "baseBranch", branch };
          label = `审查与 ${branch} 的差异`;
        } else if (type === "custom") {
          const instructions = String(document.querySelector("#review-custom-input")?.value || "").trim();
          if (!instructions) { toast("请输入自定义审查要求", "error"); break; }
          payload = { type: "custom", instructions };
          label = "自定义代码审查";
        }
        if (payload) send("startReview", { target: payload, label });
        break;
      }
      case "refreshGitStatus": send("refreshGitStatus"); break;
      case "dismissError": send("dismissError"); break;
      case "dismissInfo": send("dismissInfo"); break;
      case "openSearch":
        state.threadSearch.results = [];
        state.threadSearch.error = "";
        threadSearchQuery = "";
        localModal = "search";
        renderModal();
        requestAnimationFrame(() => document.querySelector("#thread-search-input")?.focus());
        break;
      case "openMore":
        configDraftInstructions = null;
        accountMenu = null;
        renderPopover();
        settingsPage = target.dataset.page || "general";
        settingsSkeletonPage = settingsPage;
        settingsSkeletonUntil = Date.now() + 220;
        localModal = "more";
        if (settingsPage === "archived") send("refreshArchivedThreads");
        if (settingsPage === "hooks") send("refreshHooks");
        if (settingsPage === "git") send("refreshGitStatus");
        if (settingsPage === "modelProviders") send("refreshModelProviders");
        if (settingsPage === "import" && !(state.externalAgent?.items || []).length) {
          send("detectExternalAgentConfig");
        }
        renderModal();
        setTimeout(() => {
          if (localModal === "more" && settingsPage === settingsSkeletonPage) {
            settingsSkeletonPage = null;
            renderModal();
          }
        }, 230);
        break;
      case "setSettingsPage":
        settingsPage = target.dataset.page || "general";
        settingsSkeletonPage = settingsPage;
        settingsSkeletonUntil = Date.now() + 220;
        if (settingsPage === "archived") send("refreshArchivedThreads");
        if (settingsPage === "hooks") send("refreshHooks");
        if (settingsPage === "git") send("refreshGitStatus");
        if (settingsPage === "modelProviders") send("refreshModelProviders");
        if (settingsPage === "import" && !(state.externalAgent?.items || []).length) {
          send("detectExternalAgentConfig");
        }
        renderModal();
        setTimeout(() => {
          if (localModal === "more" && settingsPage === settingsSkeletonPage) {
            settingsSkeletonPage = null;
            renderModal();
          }
        }, 230);
        break;
      case "openSettingsCapabilities":
        capTab = Number(target.dataset.tab || 0);
        capabilitySkeletonTab = capTab;
        capabilitySkeletonUntil = Date.now() + 220;
        localModal = null;
        send("showCapabilities");
        renderModal();
        setTimeout(() => {
          if (capabilitySkeletonTab === capTab) {
            capabilitySkeletonTab = null;
            renderModal();
          }
        }, 230);
        break;
      case "toggleDefaultPermissions": {
        const next = state.permission.mode === "read-only" ? "ask" : "read-only";
        send("selectPermission", { mode: next });
        break;
      }
      case "toggleFullAccess": {
        const next = state.permission.mode === "full-access" ? "ask" : "full-access";
        if (next === "full-access" && state.permission.mode !== "full-access") {
          permissionConfirmOpen = true;
          renderModal();
          break;
        }
        send("selectPermission", { mode: next });
        break;
      }
      case "chooseDefaultWorkingDirectory": send("chooseDefaultWorkingDirectory"); break;
      case "togglePreventSleep":
        send("setPreventSleep", { enabled: !state.connection.preventSleepWhileRunning });
        break;
      case "toggleTaskNotifications":
        send("setTaskCompletionNotifications", { enabled: !state.connection.taskCompletionNotificationsEnabled });
        break;
      case "refreshHooks": send("refreshHooks"); break;
      case "toggleHook": send("toggleHook", { hookId: target.dataset.hookId || "" }); break;
      case "refreshArchivedThreads": send("refreshArchivedThreads"); break;
      case "unarchiveThread": send("unarchiveThread", { threadId: target.dataset.threadId || "" }); break;
      case "archiveThread": send("archiveThread", { threadId: target.dataset.threadId || "" }); break;
      case "toggleAccountMenu":
        accountMenu = accountMenu ? null : { submenu: "" };
        projectMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        renderPopover();
        event.stopPropagation();
        break;
      case "toggleAccountList":
        if (accountMenu) {
          accountMenu = { ...accountMenu, submenu: accountMenu.submenu === "accounts" ? "" : "accounts" };
          projectMenu = null;
          modelMenu = null;
          permissionMenu = null;
          envMenu = null;
          threadMenu = null;
          if (accountMenu.submenu === "accounts") send("refreshAccounts");
          renderPopover();
          event.stopPropagation();
        }
        break;
      case "toggleAccountHelp":
        if (accountMenu) {
          accountMenu = { ...accountMenu, submenu: accountMenu.submenu === "help" ? "" : "help" };
          projectMenu = null;
          modelMenu = null;
          permissionMenu = null;
          envMenu = null;
          threadMenu = null;
          renderPopover();
          event.stopPropagation();
        }
        break;
      case "addAccount":
        send("addAccount");
        renderPopover();
        event.stopPropagation();
        break;
      case "switchAccount":
      case "signInSavedAccount": {
        const accountId = target.dataset.accountId || "";
        if (!accountId) break;
        if (state.connection.isBusy) {
          toast("当前账号仍有任务运行，请先停止或等待任务完成", "error");
          break;
        }
        send("switchAccount", { accountId });
        event.stopPropagation();
        break;
      }
      case "openClientPage": {
        const page = target.dataset.page || "";
        accountMenu = null;
        renderPopover();
        if (nativeRoute) closeNativeRoute();
        if (page) send("openChatGPTPage", { page });
        break;
      }
      case "openDot":
      case "openLibrary":
      case "webScheduled":
      case "webPlugins":
      case "oauthBridge":
        openNativeRoute(action);
        break;
      case "refreshNativeRoute": {
        const route = target.dataset.route || nativeRoute;
        if (route && localNativeRoutes.has(route)) {
          if (route === "openDot") send("refreshDot");
          else loadLocalNativeRoute(route, { force: true });
        }
        break;
      }
      case "toggleNativeScheduledForm": {
        const data = nativeRouteData.webScheduled;
        data.creating = !data.creating;
        renderMain();
        setTimeout(() => document.querySelector(data.creating ? "#scheduled-title-input" : "#scheduled-title-input")?.focus(), 0);
        break;
      }
      case "toggleScheduledTask": {
        const id = target.dataset.taskId || "";
        const enabled = target.dataset.enabled === "true";
        if (!id) break;
        target.disabled = true;
        nativeWebFetch("/backend-api/automations/set_status", "POST", { jawbone_id: id, is_enabled: enabled })
          .then(() => loadLocalNativeRoute("webScheduled", { force: true }))
          .catch((error) => { toast(localRouteErrorMessage(error), "error"); target.disabled = false; });
        break;
      }
      case "deleteScheduledTask": {
        const id = target.dataset.taskId || "";
        if (!id) break;
        target.disabled = true;
        nativeWebFetch("/backend-api/automations/remove", "POST", { automation_id: id })
          .then(() => loadLocalNativeRoute("webScheduled", { force: true }))
          .catch((error) => { toast(localRouteErrorMessage(error), "error"); target.disabled = false; });
        break;
      }
      case "installWebPlugin":
      case "uninstallWebPlugin": {
        const id = target.dataset.pluginId || "";
        const suffix = action === "installWebPlugin" ? "install" : "uninstall";
        if (!id) break;
        target.disabled = true;
        nativeWebFetch(`/backend-api/ps/plugins/${encodeURIComponent(id)}/${suffix}`, "POST", {})
          .then(() => loadLocalNativeRoute("webPlugins", { force: true }))
          .catch((error) => { toast(localRouteErrorMessage(error), "error"); target.disabled = false; });
        break;
      }
      case "openChatGPTWebSession": {
        const resumeRoute = nativeRoute && localNativeRoutes.has(nativeRoute) ? nativeRoute : null;
        pendingLocalRouteAfterWebLogin = resumeRoute;
        nativeWebAuthSucceeded = false;
        openNativeRoute("webLogin");
        break;
      }
      case "openDotWeb": {
        openNativeRoute("webDotSetup");
        break;
      }
      case "openUsageSettings":
        openNativeRoute("usageSettings");
        break;
      case "oauthBridgeRefresh":
        oauthBridgeLastRefresh = Date.now();
        send("oauthBridgeRefresh");
        break;
      case "oauthBridgeAdd":
        oauthBridgeEditor = oauthBridgeDefaultEditor();
        renderModal();
        setTimeout(() => $("#oauth-bridge-field-name")?.focus(), 0);
        break;
      case "oauthBridgeEdit": {
        const serviceId = target.dataset.serviceId || "";
        const service = (state.oauthBridge?.services || []).find((item) => item.id === serviceId);
        if (!service) break;
        oauthBridgeEditor = oauthBridgeEditorFromService(service);
        renderModal();
        setTimeout(() => $("#oauth-bridge-field-name")?.focus(), 0);
        break;
      }
      case "oauthBridgeCloseEditor":
        oauthBridgeEditor = null;
        renderModal();
        break;
      case "oauthBridgeGenerateKey":
        if (!oauthBridgeEditor) break;
        syncOAuthBridgeEditorFromForm();
        oauthBridgeEditor.apiKey = oauthBridgeRandomKey();
        renderModal();
        break;
      case "oauthBridgeSubmitEditor":
        submitOAuthBridgeEditor();
        break;
      case "oauthBridgeSelectApp":
        oauthBridgeSelectedAppType = target.dataset.appType || "";
        renderMain();
        break;
      case "oauthBridgeOpenMapping": {
        const appType = target.dataset.appType || oauthBridgeSelectedApp(state.oauthBridge || {})?.appType || "codex";
        const editor = oauthBridgeMappingDefaultEditor(appType);
        if (!editor) {
          toast("请先添加桥接服务", "error");
          break;
        }
        oauthBridgeMappingEditor = editor;
        renderModal();
        setTimeout(() => $("#oauth-mapping-name")?.focus(), 0);
        break;
      }
      case "oauthBridgeCloseMapping":
        oauthBridgeMappingEditor = null;
        renderModal();
        break;
      case "oauthBridgeSubmitMapping":
        submitOAuthBridgeMapping();
        break;
      case "oauthBridgeStartService":
      case "oauthBridgeStopService":
      case "oauthBridgeRestartService":
      case "oauthBridgeRefreshModels":
      case "oauthBridgeRefreshOAuth": {
        const serviceId = target.dataset.serviceId || "";
        if (!serviceId) break;
        send(action, { serviceId });
        break;
      }
      case "oauthBridgeSwitchProvider": {
        const appType = target.dataset.appType || "";
        const providerId = target.dataset.providerId || "";
        if (!appType || !providerId) break;
        send("oauthBridgeSwitchProvider", {
          appType,
          providerId,
          forceRestart: target.dataset.force === "true",
        });
        break;
      }
      case "oauthBridgeLoadLogs": {
        const serviceId = target.dataset.serviceId || "";
        const stream = target.dataset.stream || "stdout";
        if (!serviceId) break;
        oauthBridgeLogTarget = { serviceId, stream };
        send("oauthBridgeLoadLogs", oauthBridgeLogTarget);
        renderMain();
        break;
      }
      case "oauthBridgeCopyLog": {
        const text = state.oauthBridge?.log?.text || "";
        if (!text) {
          toast("没有可复制的日志", "error");
          break;
        }
        send("copyText", { text });
        toast("已复制日志", "ok");
        break;
      }
      case "oauthBridgeCloseLog": {
        const hadLog = Boolean(oauthBridgeLogTarget);
        oauthBridgeLogTarget = null;
        if (hadLog) send("oauthBridgeClearLogs");
        renderMain();
        break;
      }
      case "oauthBridgeDelete":
        oauthBridgeDeleteId = target.dataset.serviceId || "";
        localModal = "deleteOAuthBridge";
        renderModal();
        break;
      case "oauthBridgeCloseDelete":
        localModal = null;
        oauthBridgeDeleteId = "";
        renderModal();
        break;
      case "oauthBridgeConfirmDelete": {
        const serviceId = target.dataset.serviceId || oauthBridgeDeleteId || "";
        if (!serviceId) break;
        send("oauthBridgeDeleteService", { serviceId });
        break;
      }
      case "oauthBridgeReauthorize":
        send("oauthBridgeReauthorize");
        break;
      case "oauthBridgeOpenCCSwitch":
        send("oauthBridgeOpenCCSwitch");
        break;
      case "localDot":
        localModal = "dot";
        dotDraft = "";
        send("openDot");
        renderModal();
        break;
      case "closeLocalModal":
        if (localModal === "dot") send("closeDot");
        if (localModal === "deleteOAuthBridge") oauthBridgeDeleteId = "";
        localModal = null;
        renderModal();
        break;
      case "refreshDot": send("refreshDot"); break;
      case "sendDotMessage": {
        const text = dotDraft.trim();
        if (!text) break;
        send("sendDotMessage", { text });
        dotDraft = "";
        if (nativeRoute === "openDot") renderMain();
        else renderModal();
        break;
      }
      case "openPlugins":
        capTab = 1;
        capabilitySkeletonTab = capTab;
        capabilitySkeletonUntil = Date.now() + 220;
        send("showCapabilities");
        setTimeout(() => {
          if (capabilitySkeletonTab === capTab) {
            capabilitySkeletonTab = null;
            renderModal();
          }
        }, 230);
        break;
      case "showCapabilities":
        capabilitySkeletonTab = capTab;
        capabilitySkeletonUntil = Date.now() + 220;
        send("showCapabilities");
        setTimeout(() => {
          if (capabilitySkeletonTab === capTab) {
            capabilitySkeletonTab = null;
            renderModal();
          }
        }, 230);
        break;
      case "closeCapabilities": send("closeCapabilities"); break;
      case "refreshCapabilities": send("refreshCapabilities"); break;
      case "setCapTab":
        capTab = Number(target.dataset.tab || 0);
        capabilitySkeletonTab = capTab;
        capabilitySkeletonUntil = Date.now() + 220;
        renderModal();
        setTimeout(() => {
          if (capabilitySkeletonTab === capTab) {
            capabilitySkeletonTab = null;
            renderModal();
          }
        }, 230);
        break;
      case "toggleSkill": send("toggleSkill", { name: target.dataset.name || "" }); break;
      case "reconcilePlugins": send("reconcilePlugins"); break;
      case "togglePlugin":
        send("togglePlugin", { pluginId: target.dataset.pluginId || "" });
        break;
      case "uninstallPlugin":
        pluginUninstallId = target.dataset.pluginId || "";
        localModal = "uninstallPlugin";
        renderModal();
        break;
      case "confirmUninstallPlugin":
        send("uninstallPlugin", { pluginId: target.dataset.pluginId || pluginUninstallId || "" });
        pluginUninstallId = null;
        localModal = null;
        renderModal();
        break;
      case "toggleApp":
        send("toggleApp", { appId: target.dataset.appId || "" });
        break;
      case "installPluginDirect":
        send("installPlugin", {
          name: target.dataset.pluginName || "",
          marketplacePath: null,
          remoteMarketplaceName: null,
        });
        break;
      case "installPlugin":
        if (!capDraft.pluginName.trim()) {
          toast("请先填写插件名称", "error");
        } else {
          send("installPlugin", {
            name: capDraft.pluginName.trim(),
            marketplacePath: capDraft.pluginMarketplace.trim() || null,
            remoteMarketplaceName: capDraft.pluginRemote.trim() || null,
          });
        }
        break;
      case "addMarketplace":
        if (!capDraft.marketplaceSource.trim()) {
          toast("请输入 Marketplace Git URL 或本地路径", "error");
        } else {
          send("addMarketplace", { source: capDraft.marketplaceSource.trim() });
        }
        break;
      case "reloadMCP": send("reloadMCP"); break;
      case "mcpOAuthLogin":
        send("mcpOAuthLogin", { name: target.dataset.name || "" });
        break;
      case "addMCP":
        if (!capDraft.mcpName.trim() || (!capDraft.mcpCommand.trim() && !capDraft.mcpUrl.trim())) {
          toast("请填写 MCP 名称，并填写 command 或 HTTP URL", "error");
        } else {
          send("addMCP", {
            name: capDraft.mcpName.trim(),
            command: capDraft.mcpCommand.trim(),
            arguments: parseLines(capDraft.mcpArgs),
            environment: parseEnvironment(capDraft.mcpEnv),
            url: capDraft.mcpUrl.trim(),
          });
        }
        break;
      case "openSkillsDirectory": send("openSkillsDirectory"); break;
      case "openPluginsDirectory": send("openPluginsDirectory"); break;
      case "openMCPConfigFile": send("openMCPConfigFile"); break;
      case "resolveApproval": send("resolveApproval", { accept: target.dataset.accept === "true" }); break;
      case "toggleSidebar": setSidebarCollapsed(!sidebarCollapsed); break;
      case "toggleQuotaPopover":
        quotaLocked = !quotaLocked;
        renderSidebar();
        if (quotaLocked) send("refreshRateLimits");
        break;
      case "refreshRateLimits": send("refreshRateLimits"); break;
      case "openUsageSettings": send("openChatGPTPage", { page: "usageSettings" }); break;
      case "refreshConfig":
        configDraftInstructions = null;
        send("refreshConfig");
        break;
      case "saveGlobalInstructions": {
        const input = $("#global-instructions-input");
        if (!input) break;
        configDraftInstructions = input.value;
        send("saveGlobalInstructions", { text: input.value });
        break;
      }
      case "interruptTurn":
        send("interruptTurn", { threadId: target.dataset.threadId || state.selectedThreadID || "" });
        break;
      case "compactThread":
        send("compactThread", { threadId: target.dataset.threadId || state.selectedThreadID || "" });
        break;
      case "removeQueuedMessage":
        send("removeQueuedMessage", {
          threadId: target.dataset.threadId || state.selectedThreadID || "",
          queuedId: target.dataset.queuedId || "",
        });
        break;
      case "startQueuedMessage":
        send("startQueuedMessage", {
          threadId: target.dataset.threadId || state.selectedThreadID || "",
          queuedId: target.dataset.queuedId || "",
        });
        break;
      case "toggleVoice":
        if (state.voice.isPresented) {
          stopVoiceInteraction();
        } else {
          voiceMuted = false;
          startVoiceInteraction();
        }
        break;
      case "toggleDictation":
        if (dictationActive) {
          dictationActive = false;
          dictationBase = "";
          send("stopDictation");
          render();
        } else {
          dictationBase = composerDraft;
          dictationActive = true;
          send("startDictation");
          render();
        }
        break;
      case "stopVoice": stopVoiceInteraction(); break;
      case "toggleVoiceMute":
        voiceMuted = !voiceMuted;
        if (voiceCapture && voiceMuted) voiceCapture.pending = [];
        renderVoice();
        break;
      case "refreshVoiceSettings": send("refreshVoiceSettings"); break;
      default: break;
    }
  });

  document.addEventListener("input", (event) => {
    const target = event.target;
    if (!target) return;
    if (target.matches?.("[data-oauth-field]") && oauthBridgeEditor) {
      const field = target.dataset.oauthField;
      if (field) oauthBridgeEditor[field] = target.type === "checkbox" ? target.checked : target.value;
      return;
    }
    if (target.id === "composer-input") {
      composerDraft = target.value;
      slashMenuDismissed = false;
      const previousMentionQuery = mentionContext?.query ?? null;
      const caret = Number.isInteger(target.selectionStart) ? target.selectionStart : composerDraft.length;
      mentionContext = findMentionContext(composerDraft, caret);
      if (mentionContext) {
        mentionMenuDismissed = false;
        if (previousMentionQuery !== mentionContext.query) mentionSelectionIndex = 0;
        scheduleMentionSearch(mentionContext);
      } else if (previousMentionQuery !== null) {
        mentionMenuDismissed = false;
        mentionSearchQuery = null;
      }
      const slashItems = currentSlashItems();
      const query = composerDraft.startsWith("/") ? composerDraft.slice(1).toLowerCase() : "";
      const exactIndex = query && slashItems.length
        ? slashItems.findIndex((command) => command.name === query || (command.aliases || []).includes(query))
        : -1;
      slashSelectionIndex = exactIndex >= 0 ? exactIndex : 0;
      autoResize(target);
      updateSlashMenu();
      const sendButton = document.querySelector('[data-action="sendPrompt"]');
      if (sendButton) sendButton.disabled = !(composerDraft.trim() || composerAttachments.length);
      return;
    }
    if (target.id === "project-name-input" && projectModal) {
      projectModal.name = target.value;
      const submit = document.querySelector('[data-action="submitProjectModal"]');
      if (submit) submit.disabled = !(projectModal.name.trim() && (projectModal.roots || []).length);
      return;
    }
    if (target.id === "global-instructions-input") {
      configDraftInstructions = target.value;
      return;
    }
    if (target.id === "thread-rename-input") {
      renameThreadName = target.value;
      return;
    }
    if (target.id === "thread-search-input") {
      const term = target.value;
      threadSearchQuery = term;
      clearTimeout(threadSearchTimer);
      threadSearchTimer = setTimeout(() => send("searchThreads", { term }), 220);
      return;
    }
    if (target.id === "model-dial-range") {
      const model = currentModel();
      const efforts = model?.supportedReasoningEfforts || [];
      const index = Math.max(0, Math.min(efforts.length - 1, Number(target.value || 0)));
      const effort = efforts[index] || "";
      const effortLabel = document.querySelector("#model-dial-effort-text");
      if (effortLabel) effortLabel.textContent = reasoningLabel(effort);
      const geometry = dialGeometry(efforts, index);
      const track = document.querySelector(".model-dial-track");
      if (track) track.style.setProperty("--dial-fill", geometry.fill);
      document.querySelectorAll(".model-dial-dot").forEach((dot, dotIndex) => {
        if (geometry.positions[dotIndex]) dot.style.left = geometry.positions[dotIndex];
        dot.classList.toggle("active", dotIndex === index);
      });
      return;
    }
    if (target.id === "settings-search-input") {
      settingsSearch = target.value;
      render();
      return;
    }
    if (target.id === "dot-message-input") {
      dotDraft = target.value;
      return;
    }
    if (target.id === "location-search-input" || target.id === "project-search-input") {
      filterEnvPopoverOptions(target.value);
      return;
    }
    if (target.id === "library-query-input") {
      libraryQueryDraft = target.value;
      return;
    }
    if (target.id === "plugin-query-input") {
      pluginQueryDraft = target.value;
      return;
    }
    if (target.id === "scheduled-title-input") scheduledDraft.title = target.value;
    if (target.id === "scheduled-schedule-input") scheduledDraft.schedule = target.value;
    if (target.id === "scheduled-prompt-input") scheduledDraft.prompt = target.value;
    if (target.id === "plugin-name") capDraft.pluginName = target.value;
    if (target.id === "plugin-marketplace") capDraft.pluginMarketplace = target.value;
    if (target.id === "plugin-remote") capDraft.pluginRemote = target.value;
    if (target.id === "marketplace-source") capDraft.marketplaceSource = target.value;
    if (target.id === "mcp-name") capDraft.mcpName = target.value;
    if (target.id === "mcp-url") capDraft.mcpUrl = target.value;
    if (target.id === "mcp-command") capDraft.mcpCommand = target.value;
    if (target.id === "mcp-args") capDraft.mcpArgs = target.value;
    if (target.id === "mcp-env") capDraft.mcpEnv = target.value;
  });

  document.addEventListener("selectionchange", () => {
    const input = document.querySelector("#composer-input");
    if (!input || document.activeElement !== input) return;
    const caret = Number.isInteger(input.selectionStart) ? input.selectionStart : input.value.length;
    const nextContext = findMentionContext(input.value, caret);
    const sameContext = Boolean(nextContext && mentionContext
      && nextContext.query === mentionContext.query
      && nextContext.start === mentionContext.start
      && nextContext.end === mentionContext.end);
    if (sameContext) return;
    mentionContext = nextContext;
    if (mentionContext) {
      mentionMenuDismissed = false;
      mentionSelectionIndex = 0;
      scheduleMentionSearch(mentionContext);
    } else {
      mentionSearchQuery = null;
    }
    updateSlashMenu();
  });

  document.addEventListener("change", (event) => {
    const target = event.target;
    if (target?.matches?.("[data-oauth-field]") && oauthBridgeEditor) {
      const field = target.dataset.oauthField;
      if (field) oauthBridgeEditor[field] = target.type === "checkbox" ? target.checked : target.value;
      return;
    }
    if (target?.matches?.("[data-external-index]")) {
      const index = Number(target.dataset.externalIndex);
      if (Number.isInteger(index) && index >= 0) {
        if (target.checked) externalAgentSelections.add(index);
        else externalAgentSelections.delete(index);
      }
      renderModal();
      return;
    }
    if (target?.id === "voice-select") {
      send("selectVoice", { voice: target.value || "" });
    }
    if (target?.id === "model-dial-range") {
      const efforts = currentModel()?.supportedReasoningEfforts || [];
      const effort = efforts[Number(target.value || 0)];
      if (effort) send("selectReasoningEffort", { effort });
    }
    if (target?.id === "settings-start-screen") {
      startScreen = target.value === "new" ? "new" : "last";
      try { localStorage.setItem("local.chatgpt.plus.start-screen", startScreen); } catch (_) {}
    }
    if (target?.id === "settings-theme") {
      appearanceTheme = target.value || "dark";
      try { localStorage.setItem("local.chatgpt.plus.theme", appearanceTheme); } catch (_) {}
      render();
    }
    if (target?.id === "settings-voice-select") {
      send("selectVoice", { voice: target.value || "" });
    }
  });

  document.addEventListener("submit", (event) => {
    const form = event.target;
    if (!(form instanceof HTMLFormElement)) return;
    if (form.dataset.oauthBridgeForm === "1") {
      event.preventDefault();
      submitOAuthBridgeEditor(false);
      return;
    }
    if (form.dataset.routeSearch === "openLibrary") {
      event.preventDefault();
      nativeRouteData.openLibrary.query = libraryQueryDraft.trim();
      loadLocalNativeRoute("openLibrary", { force: true });
      return;
    }
    if (form.dataset.routeSearch === "webPlugins") {
      event.preventDefault();
      nativeRouteData.webPlugins.query = pluginQueryDraft.trim();
      loadLocalNativeRoute("webPlugins", { force: true });
      return;
    }
    if (form.dataset.nativeForm === "scheduled") {
      event.preventDefault();
      const title = scheduledDraft.title.trim();
      const prompt = scheduledDraft.prompt.trim();
      const schedule = scheduledDraft.schedule.trim();
      if (!title || !prompt || !schedule) {
        toast("请填写任务名称、提示词和计划", "error");
        return;
      }
      const submit = form.querySelector('button[type="submit"]');
      if (submit) submit.disabled = true;
      const timezone = Intl.DateTimeFormat().resolvedOptions().timeZone || "UTC";
      nativeWebFetch("/backend-api/automations/save", "POST", {
        title,
        prompt,
        schedule,
        is_enabled: true,
        notifications_enabled: true,
        email_enabled: false,
        default_timezone: timezone,
      }).then(() => {
        nativeRouteData.webScheduled.creating = false;
        scheduledDraft = { title: "", prompt: "", schedule: "" };
        return loadLocalNativeRoute("webScheduled", { force: true });
      }).catch((error) => {
        toast(localRouteErrorMessage(error), "error");
        if (submit) submit.disabled = false;
      });
    }
  });

  document.addEventListener("compositionstart", (event) => {
    if (event.target?.id === "composer-input" || event.target?.id === "dot-message-input") {
      imeCompositionActive = true;
      lastImeCompositionEndedAt = 0;
    }
  });

  document.addEventListener("compositionend", (event) => {
    if (event.target?.id === "composer-input" || event.target?.id === "dot-message-input") {
      imeCompositionActive = false;
      lastImeCompositionEndedAt = Date.now();
      window.setTimeout(() => {
        if (!imeCompositionActive) lastImeCompositionEndedAt = 0;
      }, 180);
    }
  });

  document.addEventListener("paste", (event) => {
    const target = event.target;
    if (!target || target.id !== "composer-input") return;
    const clipboard = event.clipboardData;
    if (!clipboard) return;
    const imageFiles = [];
    for (const item of Array.from(clipboard.items || [])) {
      if (item?.kind !== "file" || !String(item.type || "").startsWith("image/")) continue;
      const file = item.getAsFile();
      if (file) imageFiles.push(file);
    }
    if (!imageFiles.length) {
      for (const file of Array.from(clipboard.files || [])) {
        if (file && String(file.type || "").startsWith("image/")) imageFiles.push(file);
      }
    }
    if (!imageFiles.length) return;
    event.preventDefault();
    const stamp = new Date().toISOString().replace(/[:.]/g, "-");
    imageFiles.forEach((file, index) => {
      const reader = new FileReader();
      reader.onload = () => {
        const dataURL = String(reader.result || "");
        if (!dataURL.includes("base64,")) {
          toast("粘贴图片失败：无法读取截图内容", "error");
          return;
        }
        send("savePastedAttachment", {
          name: `截图-${stamp}-${index + 1}`,
          mimeType: file.type || "image/png",
          dataBase64: dataURL,
        });
      };
      reader.onerror = () => toast("粘贴图片失败：无法读取截图内容", "error");
      reader.readAsDataURL(file);
    });
  });

  document.addEventListener("keydown", (event) => {
    if (event.target?.id === "sidebar-resizer") {
      const step = event.shiftKey ? 32 : 16;
      if (event.key === "ArrowLeft") {
        event.preventDefault();
        applySidebarWidth(sidebarWidth - step, true);
        return;
      }
      if (event.key === "ArrowRight") {
        event.preventDefault();
        applySidebarWidth(sidebarWidth + step, true);
        return;
      }
      if (event.key === "Home") {
        event.preventDefault();
        applySidebarWidth(SIDEBAR_MIN_WIDTH, true);
        return;
      }
      if (event.key === "End") {
        event.preventDefault();
        applySidebarWidth(sidebarMaxWidth(), true);
        return;
      }
    }
    const editableTarget = Boolean(event.target?.matches?.("input, textarea, [contenteditable='true']"));
    if (!editableTarget && (event.metaKey || event.ctrlKey) && event.shiftKey && event.key.toLowerCase() === "u") {
      const activeThreadId = state.selectedThreadID || "";
      if (activeThreadId) {
        event.preventDefault();
        send("markThreadUnread", { threadId: activeThreadId });
        return;
      }
    }
    if (!editableTarget && event.shiftKey && event.key === "Escape" && unreadThreadCount() > 0) {
      event.preventDefault();
      send("clearAllUnreads");
      return;
    }
    if ((event.metaKey || event.ctrlKey) && event.altKey && event.key.toLowerCase() === "e") {
      event.preventDefault();
      document.querySelector('[data-action="openEnvMenu"][data-env-menu="location"]')?.click();
      return;
    }
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "b") {
      event.preventDefault();
      setSidebarCollapsed(!sidebarCollapsed);
      return;
    }
    if ((event.metaKey || event.ctrlKey) && event.shiftKey && event.key.toLowerCase() === "m") {
      event.preventDefault();
      document.querySelector('[data-action="openModelDial"]')?.click();
      return;
    }
    if ((event.metaKey || event.ctrlKey) && event.key === ".") {
      event.preventDefault();
      document.querySelector('[data-action="openDot"]')?.click();
      return;
    }
    if (event.target?.id === "composer-input") {
      if (isMentionMenuActive()) {
        const mentionItems = currentMentionItems();
        if (mentionItems.length) {
          if (event.key === "ArrowDown") {
            event.preventDefault();
            mentionSelectionIndex = (mentionSelectionIndex + 1) % mentionItems.length;
            updateSlashMenu();
            return;
          }
          if (event.key === "ArrowUp") {
            event.preventDefault();
            mentionSelectionIndex = (mentionSelectionIndex - 1 + mentionItems.length) % mentionItems.length;
            updateSlashMenu();
            return;
          }
          if (event.key === "Tab" || shouldSubmitOnEnter(event)) {
            event.preventDefault();
            applyMentionItem(mentionItems[Math.max(0, Math.min(mentionItems.length - 1, mentionSelectionIndex))]);
            return;
          }
        }
        if (event.key === "Escape") {
          event.preventDefault();
          mentionMenuDismissed = true;
          updateSlashMenu();
          return;
        }
      }
      const slashItems = isSlashMenuActive() ? currentSlashItems() : [];
      if (slashItems.length) {
        if (event.key === "ArrowDown") {
          event.preventDefault();
          slashSelectionIndex = (slashSelectionIndex + 1) % slashItems.length;
          updateSlashMenu();
          return;
        }
        if (event.key === "ArrowUp") {
          event.preventDefault();
          slashSelectionIndex = (slashSelectionIndex - 1 + slashItems.length) % slashItems.length;
          updateSlashMenu();
          return;
        }
        if (event.key === "Tab" || shouldSubmitOnEnter(event)) {
          event.preventDefault();
          const command = slashItems[Math.max(0, Math.min(slashItems.length - 1, slashSelectionIndex))];
          if (!command) return;
          if (command.requiresArgs) {
            composerDraft = `/${command.name} `;
            slashMenuDismissed = true;
            event.target.value = composerDraft;
            autoResize(event.target);
            updateSlashMenu();
          } else {
            executeSlashCommand(`/${command.name}`);
          }
          return;
        }
        if (event.key === "Escape") {
          event.preventDefault();
          slashMenuDismissed = true;
          updateSlashMenu();
          return;
        }
      }
      if (isSlashMenuActive() && event.key === "Escape") {
        event.preventDefault();
        slashMenuDismissed = true;
        updateSlashMenu();
        return;
      }
      if (shouldSubmitOnEnter(event)) {
        event.preventDefault();
        submitComposer();
        return;
      }
    }
    if (event.target?.id === "dot-message-input" && shouldSubmitOnEnter(event)) {
      event.preventDefault();
      document.querySelector('[data-action="sendDotMessage"]')?.click();
    }
    if (event.target?.id === "project-name-input" && event.key === "Enter" && !isImeComposingEvent(event)) {
      event.preventDefault();
      const submit = document.querySelector('[data-action="submitProjectModal"]');
      if (submit && !submit.disabled) submit.click();
      return;
    }
    if (event.key === "Escape") {
      if (permissionConfirmOpen) {
        permissionConfirmOpen = false;
        renderModal();
      } else if (visualizationModal) {
        visualizationModal = null;
        renderModal();
      } else if (projectMenu || recentMenu || modelMenu || permissionMenu || envMenu || accountMenu || threadMenu || messageMenu) {
        projectMenu = null;
        recentMenu = null;
        modelMenu = null;
        permissionMenu = null;
        envMenu = null;
        accountMenu = null;
        threadMenu = null;
        messageMenu = null;
        renderPopover();
      } else if (diffModal) {
        diffModal = null;
        renderModal();
      } else if (previewPanel) {
        previewPanel = null;
        render();
      } else if (projectModal) {
        projectModal = null;
        renderModal();
      } else if (localModal) {
        localModal = null;
        renderModal();
      } else if (quotaLocked) {
        quotaLocked = false;
        renderSidebar();
      }
    }
  });

  window.addEventListener("resize", () => {
    projectMenu = null;
    modelMenu = null;
    permissionMenu = null;
    envMenu = null;
    accountMenu = null;
    threadMenu = null;
    messageMenu = null;
    renderPopover();
    if (quotaLocked) {
      quotaLocked = false;
      renderSidebar();
    }
  });

  document.addEventListener("pointerdown", (event) => {
    const sidebarResizer = event.target.closest?.("#sidebar-resizer");
    if (sidebarResizer) {
      event.preventDefault();
      const sidebar = $("#sidebar");
      sidebarResize = {
        startX: event.clientX,
        startWidth: Math.round(sidebar?.getBoundingClientRect?.().width || sidebarWidth),
      };
      document.body.classList.add("resizing-sidebar");
      try { sidebarResizer.setPointerCapture?.(event.pointerId); } catch (_) {}
      return;
    }
    const resizer = event.target.closest?.("[data-resize-panel]");
    if (!resizer) return;
    event.preventDefault();
    rightPanelResize = { startX: event.clientX, startWidth: summaryPanelWidth };
    document.body.classList.add("resizing-right-panel");
  });

  document.addEventListener("pointermove", (event) => {
    if (sidebarResize) {
      applySidebarWidth(sidebarResize.startWidth + (event.clientX - sidebarResize.startX), false, true);
      return;
    }
    if (!rightPanelResize) return;
    const maxWidth = Math.max(320, Math.min(720, Math.floor(window.innerWidth * 0.56)));
    summaryPanelWidth = Math.max(320, Math.min(maxWidth, rightPanelResize.startWidth - (event.clientX - rightPanelResize.startX)));
    const panel = document.querySelector(".right-panel");
    if (panel) panel.style.width = `${summaryPanelWidth}px`;
  });

  const finishPointerResize = () => {
    if (sidebarResize) {
      sidebarResize = null;
      document.body.classList.remove("resizing-sidebar");
      applySidebarWidth(sidebarWidth, true, true);
      return;
    }
    if (!rightPanelResize) return;
    rightPanelResize = null;
    document.body.classList.remove("resizing-right-panel");
    try { localStorage.setItem("local.chatgpt.plus.summary-panel-width", String(Math.round(summaryPanelWidth))); } catch (_) {}
  };
  document.addEventListener("pointerup", finishPointerResize);
  document.addEventListener("pointercancel", finishPointerResize);

  document.addEventListener("dblclick", (event) => {
    if (!event.target.closest?.("#sidebar-resizer")) return;
    event.preventDefault();
    applySidebarWidth(SIDEBAR_DEFAULT_WIDTH, true, true);
  });

  document.addEventListener("scroll", (event) => {
    const target = event.target;
    if (!(target instanceof Element) || !target.classList.contains("messages-scroll")) return;
    if (state.selectedThreadID === null) return;
    messageScrollThreadID = state.selectedThreadID;
    messageScrollTop = target.scrollTop;
    const remaining = target.scrollHeight - target.scrollTop - target.clientHeight;
    messageScrollPinnedToBottom = remaining <= 48;
  }, true);

  document.addEventListener("visibilitychange", syncLiveDurationClock);

  const markManualMessageScroll = (event, allowPassiveTarget = true) => {
    const target = event.target instanceof Element ? event.target.closest(".messages-scroll") : null;
    if (!target) return;
    if (!allowPassiveTarget && event.target !== target) {
      const bounds = target.getBoundingClientRect();
      if (event.clientX < bounds.right - 18) return;
    }
    messageScrollUserRevision += 1;
    messageScrollUserIntentUntil = Date.now() + 300;
    messageScrollPinnedToBottom = false;
  };
  document.addEventListener("wheel", markManualMessageScroll, { capture: true, passive: true });
  document.addEventListener("pointerdown", (event) => markManualMessageScroll(event, false), { capture: true, passive: true });
  document.addEventListener("touchstart", markManualMessageScroll, { capture: true, passive: true });
  document.addEventListener("keydown", (event) => {
    if (!["ArrowUp", "ArrowDown", "PageUp", "PageDown", "Home", "End", " "].includes(event.key)) return;
    markManualMessageScroll(event);
  }, true);

  if (bootSkeletonActive) renderBootSkeleton();
  const finishBootSkeleton = () => {
    const elapsed = Date.now() - bootSkeletonStartedAt;
    const delay = Math.max(0, 240 - elapsed);
    setTimeout(() => {
      if (!hasNativeState &&
          Date.now() - bootSkeletonStartedAt < 1500 &&
          window.webkit?.messageHandlers?.nativeBridge) {
        setTimeout(finishBootSkeleton, 180);
        return;
      }
      bootSkeletonActive = false;
      render();
    }, delay);
  };
  if (bootSkeletonActive) finishBootSkeleton();
  send("ready");
})();
