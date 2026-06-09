import SwiftUI

// MARK: - Theme Manager
// Controls dark/light mode, locale, and background effects

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var isDarkMode: Bool {
        didSet { UserDefaults.standard.set(isDarkMode, forKey: "polaris.darkMode") }
    }
    @Published var pendingLocale: AppLocale?
    @Published var locale: AppLocale {
        didSet {
            UserDefaults.standard.set(locale.rawValue, forKey: "polaris.locale")
        }
    }
    @Published var showAuroraEffect: Bool {
        didSet { UserDefaults.standard.set(showAuroraEffect, forKey: "polaris.auroraEffect") }
    }

    private init() {
        self.isDarkMode = UserDefaults.standard.object(forKey: "polaris.darkMode") as? Bool ?? true
        self.showAuroraEffect = UserDefaults.standard.object(forKey: "polaris.auroraEffect") as? Bool ?? true

        let savedLocale = UserDefaults.standard.string(forKey: "polaris.locale") ?? AppLocale.english.rawValue
        self.locale = AppLocale(rawValue: savedLocale) ?? .english
    }

    var colorScheme: ColorScheme? {
        isDarkMode ? .dark : .light
    }

    // MARK: - Restart
    func confirmLanguageChange(to newLocale: AppLocale) {
        pendingLocale = newLocale
    }

    func applyLanguageChange() {
        guard let newLocale = pendingLocale else { return }
        locale = newLocale
        pendingLocale = nil
        restartApp()
    }

    func cancelLanguageChange() {
        pendingLocale = nil
    }

    func restartApp() {
        let bundlePath = Bundle.main.bundlePath
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = ["-n", "-a", bundlePath]
        do {
            try task.run()
        } catch {
            task.launchPath = "/bin/sh"
            task.arguments = ["-c", "sleep 0.5; open -n '\(bundlePath)'"]
            task.launch()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            NSApplication.shared.terminate(nil)
        }
    }
}

// MARK: - App Locale

enum AppLocale: String, CaseIterable {
    case english = "en"
    case chinese = "zh"

    var displayName: String {
        switch self {
        case .english: return "English"
        case .chinese: return "中文"
        }
    }

    var shortName: String { rawValue }
}

// MARK: - Localized Strings

struct L10n {
    static var shared: L10n { L10n() }

    var locale: AppLocale { ThemeManager.shared.locale }

    // MARK: - General
    var appTagline: String { locale == .chinese ? "规划智慧，执行卓越。" : "Plan smart. Execute better." }
    var appDescription: String { locale == .chinese ? "AI 驱动的学习与工作规划助手" : "AI-powered study & work planning companion" }
    var yourPlans: String { locale == .chinese ? "我的计划" : "Your Plans" }
    var noPlansYet: String { locale == .chinese ? "还没有计划" : "No plans yet" }
    var createFirstPlan: String { locale == .chinese ? "创建你的第一个计划\n开始规划之旅" : "Create your first plan\nto get started" }
    var createPlan: String { locale == .chinese ? "创建新计划" : "Create Your First Plan" }
    var newPlan: String { locale == .chinese ? "新建计划" : "New Plan" }
    var settings: String { locale == .chinese ? "设置" : "Settings" }
    var cancel: String { locale == .chinese ? "取消" : "Cancel" }
    var save: String { locale == .chinese ? "保存" : "Save" }
    var delete: String { locale == .chinese ? "删除" : "Delete" }
    var closeWindow: String { locale == .chinese ? "关闭窗口" : "Close Window" }
    var polaris: String { "Polaris" }
    var version: String { "v0.0.2" }
    var user: String { locale == .chinese ? "用户" : "User" }

    // MARK: - General (parameterized)
    func shortcutOrPaste(_ shortcut: String) -> String {
        locale == .chinese ? "\(shortcut) 快捷键或粘贴计划开始" : "\(shortcut) or paste your plan to get started"
    }

    // MARK: - Auth
    var welcomeBack: String { locale == .chinese ? "欢迎回来" : "Welcome Back" }
    var signInToContinue: String { locale == .chinese ? "登录以继续你的旅程" : "Sign in to continue your journey" }
    var createAccount: String { locale == .chinese ? "创建账号" : "Create Account" }
    var startJourney: String { locale == .chinese ? "开启你的 Polaris 之旅" : "Start your journey with Polaris" }
    var username: String { locale == .chinese ? "用户名" : "Username" }
    var password: String { locale == .chinese ? "密码" : "Password" }
    var rememberMe: String { locale == .chinese ? "记住我" : "Remember me" }
    var signIn: String { locale == .chinese ? "登录" : "Sign In" }
    var noAccount: String { locale == .chinese ? "还没有账号？注册一个" : "No account? Create one" }
    var hasAccount: String { locale == .chinese ? "已有账号？去登录" : "Already have an account? Sign in" }
    var switchAccount: String { locale == .chinese ? "切换账号" : "Switch Account" }
    var changePassword: String { locale == .chinese ? "修改密码" : "Change Password" }
    var signOut: String { locale == .chinese ? "退出登录" : "Sign Out" }
    var deleteAccount: String { locale == .chinese ? "删除账户" : "Delete Account" }
    var deleteForever: String { locale == .chinese ? "永久删除" : "Delete Forever" }
    var deleteAccountConfirm: String { locale == .chinese ? "这将永久删除你的账户和所有计划，此操作不可撤销。" : "This will permanently delete your account and all plans. This cannot be undone." }
    var enterUsername: String { locale == .chinese ? "输入用户名" : "Enter username" }
    var enterPassword: String { locale == .chinese ? "输入密码" : "Enter password" }
    var navigateJourney: String { locale == .chinese ? "指引你的旅程" : "Navigate your journey" }
    var aiPoweredPlanning: String { locale == .chinese ? "AI 驱动规划，\n追踪个人成长。" : "AI-powered planning,\npersonal growth tracking." }
    var aiPlanningFeature: String { locale == .chinese ? "AI 规划" : "AI Planning" }
    var progressFeature: String { locale == .chinese ? "进度追踪" : "Progress" }
    var secureFeature: String { locale == .chinese ? "安全可靠" : "Secure" }
    var currentPassword: String { locale == .chinese ? "当前密码" : "Current Password" }
    var newPassword: String { locale == .chinese ? "新密码" : "New Password" }
    var confirmNewPassword: String { locale == .chinese ? "确认新密码" : "Confirm New Password" }
    var enterCurrentPassword: String { locale == .chinese ? "输入当前密码" : "Enter current password" }
    var enterNewPassword: String { locale == .chinese ? "输入新密码" : "Enter new password" }
    var reenterNewPassword: String { locale == .chinese ? "再次输入新密码" : "Re-enter new password" }
    var passwordChanged: String { locale == .chinese ? "密码已修改！" : "Password changed!" }
    var updatePassword: String { locale == .chinese ? "更新密码" : "Update Password" }
    var passwordsDontMatch: String { locale == .chinese ? "密码不匹配。" : "Passwords don't match." }
    var enterCredentialsPrompt: String { locale == .chinese ? "输入你要切换到的账户凭据。" : "Enter credentials for the account you want to switch to." }
    var switchButton: String { locale == .chinese ? "切换" : "Switch" }

    // MARK: - Auth (parameterized)
    func memberSince(_ dateString: String) -> String {
        locale == .chinese ? "\(dateString) 加入" : "Member since \(dateString)"
    }

    // MARK: - Plan
    var planName: String { locale == .chinese ? "计划名称" : "Plan Name" }
    var startDate: String { locale == .chinese ? "开始日期" : "Start Date" }
    var yourPlan: String { locale == .chinese ? "你的计划" : "Your Plan" }
    var pastePlanHint: String { locale == .chinese ? "粘贴你的学习或工作计划 — 越详细越好" : "Paste your study or work plan below — the more detail, the better" }
    var parseWithAI: String { locale == .chinese ? "AI 解析计划" : "Parse Plan with AI" }
    var analyzing: String { locale == .chinese ? "AI 正在分析中..." : "Analyzing with AI..." }
    var savePlan: String { locale == .chinese ? "保存计划" : "Save Plan" }
    var phases: String { locale == .chinese ? "阶段" : "Phases" }
    var days: String { locale == .chinese ? "天" : "Days" }
    var currentDay: String { locale == .chinese ? "当前天数" : "Current Day" }
    var daysRemaining: String { locale == .chinese ? "剩余天数" : "Days Remaining" }
    var progress: String { locale == .chinese ? "进度" : "Progress" }
    var completed: String { locale == .chinese ? "已完成" : "Done" }
    var markComplete: String { locale == .chinese ? "标记完成" : "Mark Complete" }
    var todayLog: String { locale == .chinese ? "今日记录" : "Today's Log" }
    var whatAccomplished: String { locale == .chinese ? "今天完成了什么？学了多久？有什么收获？..." : "What did you accomplish today? How many hours? What did you learn?..." }
    var saveLog: String { locale == .chinese ? "保存记录" : "Save Log" }
    var newPlanTitle: String { locale == .chinese ? "新建计划" : "New Plan" }
    var planNamePlaceholder: String { locale == .chinese ? "例如：iOS 开发学习路线" : "e.g., iOS Development Roadmap" }
    var noAPIKeyTitle: String { locale == .chinese ? "未配置 API 密钥" : "No API Key Configured" }
    var apiKeyRequiredMsg: String { locale == .chinese ? "需要 AI 提供商 API 密钥才能解析计划。" : "An AI provider API key is required to parse plans." }
    var parsePlanBtn: String { locale == .chinese ? "AI 解析计划" : "Parse Plan with AI" }
    var analyzingPlanBtn: String { locale == .chinese ? "AI 正在分析中..." : "Analyzing with AI..." }
    var readyToSave: String { locale == .chinese ? "准备好保存了吗？" : "Ready to save?" }
    var currentPhase: String { locale == .chinese ? "当前阶段" : "Current Phase" }
    var aiChatBtn: String { locale == .chinese ? "AI 对话" : "AI Chat" }
    var noPhasesYet: String { locale == .chinese ? "暂无阶段" : "No phases yet" }
    var noSummary: String { locale == .chinese ? "暂无摘要" : "No summary" }
    var markDayComplete: String { locale == .chinese ? "标记今天完成" : "Mark day as complete" }
    var reopen: String { locale == .chinese ? "重新打开" : "Reopen" }
    var completePct: String { locale == .chinese ? "完成" : "complete" }

    // MARK: - Plan (parameterized)
    func dayOfTotal(_ current: Int, _ total: Int) -> String {
        locale == .chinese ? "第 \(current) 天 / 共 \(total) 天" : "Day \(current) of \(total)"
    }
    func phasesCompleted(_ done: Int, _ total: Int) -> String {
        locale == .chinese ? "\(done)/\(total) 已完成" : "\(done)/\(total) completed"
    }
    func phasesDone(_ done: Int, _ total: Int) -> String {
        locale == .chinese ? "\(done)/\(total) 已完成" : "\(done)/\(total) done"
    }
    func phasesCountDays(_ phaseCount: Int, _ dayCount: Int) -> String {
        locale == .chinese ? "\(phaseCount) 个阶段 · \(dayCount) 天" : "\(phaseCount) phases · \(dayCount) days"
    }
    func charactersCount(_ count: Int) -> String {
        locale == .chinese ? "\(count) 个字符" : "\(count) characters"
    }
    func durationDays(_ d: Int) -> String {
        locale == .chinese ? "\(d)天" : "\(d)d"
    }

    // MARK: - Edit
    var editPlan: String { locale == .chinese ? "编辑计划" : "Edit Plan" }
    var manualEdit: String { locale == .chinese ? "手动编辑" : "Manual Edit" }
    var aiEdit: String { locale == .chinese ? "AI 修改" : "AI Edit" }
    var modifyInstructions: String { locale == .chinese ? "指令修改" : "Modify with Instructions" }
    var reparseNewPlan: String { locale == .chinese ? "重新解析新计划" : "Re-parse New Plan" }
    var phaseTitleLabel: String { locale == .chinese ? "阶段名称" : "Phase Title" }
    var phaseDescLabel: String { locale == .chinese ? "阶段描述" : "Description" }
    var phaseDayStartLabel: String { locale == .chinese ? "开始天数" : "Day Start" }
    var phaseDayEndLabel: String { locale == .chinese ? "结束天数" : "Day End" }
    var addPhase: String { locale == .chinese ? "添加阶段" : "Add Phase" }
    var deletePhase: String { locale == .chinese ? "删除阶段" : "Delete Phase" }
    var deletePhaseConfirm: String { locale == .chinese ? "确定要删除此阶段吗？此操作不可撤销。" : "Are you sure you want to delete this phase? This cannot be undone." }
    var saveChanges: String { locale == .chinese ? "保存修改" : "Save Changes" }
    var applyChanges: String { locale == .chinese ? "应用修改" : "Apply Changes" }
    var analyzeChanges: String { locale == .chinese ? "分析修改" : "Analyze Changes" }
    var describeChanges: String { locale == .chinese ? "描述你想要的修改..." : "Describe what you want to change..." }
    var pasteNewPlan: String { locale == .chinese ? "粘贴你的新计划..." : "Paste your new plan..." }
    var edit: String { locale == .chinese ? "编辑" : "Edit" }
    var replacedPhases: String { locale == .chinese ? "阶段已更新" : "Phases Updated" }

    // MARK: - Delete
    var deletePlan: String { locale == .chinese ? "删除计划" : "Delete Plan" }
    var deletePlanWarning: String { locale == .chinese ? "此操作不可撤销。所有阶段和每日记录将被永久删除。" : "This action cannot be undone. All phases and daily logs will be permanently deleted." }
    var typeNameToConfirm: String { locale == .chinese ? "输入计划名称以确认删除" : "Type the plan name to confirm deletion" }
    var confirmDelete: String { locale == .chinese ? "确认删除" : "Confirm Delete" }
    var planDeleted: String { locale == .chinese ? "计划已删除" : "Plan Deleted" }
    var namesDoNotMatch: String { locale == .chinese ? "名称不匹配" : "Names do not match" }

    func replacedPhasesCount(_ count: Int) -> String {
        locale == .chinese ? "已更新 \(count) 个阶段" : "\(count) phases updated"
    }

    // MARK: - Timeline
    var timelineTitle: String { locale == .chinese ? "时间线" : "Timeline" }
    var dayRange: String { locale == .chinese ? "第" : "Day " }
    var noTimelineData: String { locale == .chinese ? "暂无时间线数据" : "No timeline data available" }
    var todayLabel: String { locale == .chinese ? "今天" : "TODAY" }

    // MARK: - Timeline (parameterized)
    func dayRangeText(_ from: Int, _ to: Int) -> String {
        locale == .chinese ? "第 \(from)–\(to) 天" : "Day \(from)–\(to)"
    }

    // MARK: - AI
    var aiChat: String { locale == .chinese ? "AI 对话" : "AI Chat" }
    var todayFocus: String { locale == .chinese ? "今日重点" : "Today's focus" }
    var nextSteps: String { locale == .chinese ? "下一步" : "Next steps" }
    var encourageMe: String { locale == .chinese ? "鼓励一下" : "Encourage me" }
    var askAboutPlan: String { locale == .chinese ? "问问你的计划..." : "Ask about your plan..." }
    var polarisAI: String { locale == .chinese ? "Polaris AI" : "Polaris AI" }
    var askAboutPlanSubtitle: String { locale == .chinese ? "问问关于你计划的问题" : "Ask me anything about your plan" }
    var apiKeyRequiredSubtitle: String { locale == .chinese ? "需要 API 密钥 — 请在设置中配置" : "API key required — configure in Settings" }
    var suggestedQuestions: String { locale == .chinese ? "推荐问题" : "Suggested Questions" }
    var thinking: String { locale == .chinese ? "思考中..." : "Thinking..." }
    var you: String { locale == .chinese ? "你" : "You" }
    var aiAnalysisTitle: String { locale == .chinese ? "AI 分析" : "AI Analysis" }
    var aiAnalyzing: String { locale == .chinese ? "AI 正在分析你的计划..." : "AI is analyzing your plan..." }
    var extractingPhases: String { locale == .chinese ? "正在提取阶段、时间点和里程碑" : "Extracting phases, time points, and milestones" }
    var enterPlanPrompt: String { locale == .chinese ? "输入你的计划并点击解析，即可在此查看 AI 分析结果" : "Enter your plan and tap Parse to see the AI analysis here" }
    var duration: String { locale == .chinese ? "持续时间" : "Duration" }
    var estimatedEnd: String { locale == .chinese ? "预计结束" : "Est. End" }

    // MARK: - AI (parameterized)
    func dayRangeAI(_ from: Int, _ to: Int) -> String {
        locale == .chinese ? "第 \(from) – \(to) 天" : "Day \(from) – \(to)"
    }

    // MARK: - Settings
    var appearance: String { locale == .chinese ? "外观" : "Appearance" }
    var darkMode: String { locale == .chinese ? "深色模式" : "Dark Mode" }
    var lightMode: String { locale == .chinese ? "浅色模式" : "Light Mode" }
    var language: String { locale == .chinese ? "语言" : "Language" }
    var auroraEffect: String { locale == .chinese ? "极光/流星特效" : "Aurora & Meteor Effects" }
    var auroraDesc: String { locale == .chinese ? "在背景显示动态极光和流星效果" : "Show dynamic aurora and meteor effects in the background" }
    var autoAdvance: String { locale == .chinese ? "AI 自动推进进度" : "AI Auto-Advance Progress" }
    var autoAdvanceDesc: String { locale == .chinese ? "AI 分析每日记录并自动更新各阶段进度" : "AI analyzes each daily log and automatically updates per-phase progress" }
    var apiKeyConfigured: String { locale == .chinese ? "已配置" : "Configured" }
    var notConfigured: String { locale == .chinese ? "未配置" : "Not configured" }
    var restartRequired: String { locale == .chinese ? "需要重启" : "Restart Required" }
    var restartNow: String { locale == .chinese ? "立即重启" : "Restart Now" }
    var elegantDarkTheme: String { locale == .chinese ? "优雅的深色主题，带发光效果" : "Elegant dark theme with glow effects" }
    var cleanLightTheme: String { locale == .chinese ? "清爽的浅色主题，柔和配色" : "Clean light theme with soft colors" }
    var chooseLanguage: String { locale == .chinese ? "选择你的首选语言" : "Choose your preferred language" }
    var dynamicBgEffects: String { locale == .chinese ? "动态背景特效（仅深色模式）" : "Dynamic background effects (dark mode only)" }
    var aiProvider: String { locale == .chinese ? "AI 提供商" : "AI Provider" }
    var apiKey: String { locale == .chinese ? "API 密钥" : "API Key" }
    var model: String { locale == .chinese ? "模型" : "Model" }
    var reset: String { locale == .chinese ? "重置" : "Reset" }
    var customBaseURL: String { locale == .chinese ? "自定义 Base URL（可选）" : "Custom Base URL (optional)" }
    var keysStoredSecurely: String { locale == .chinese ? "你的 API 密钥已安全存储在你的设备上" : "Your API keys are stored securely on your device" }
    var keysNeverShared: String { locale == .chinese ? "密钥直接发送给 AI 提供商，绝不会与第三方共享。" : "Keys are sent directly to the AI provider and are never shared with third parties." }
    var clear: String { locale == .chinese ? "清除" : "Clear" }

    // MARK: - Settings (parameterized)
    func changeLanguageRestart(_ langName: String) -> String {
        locale == .chinese ? "将语言切换为\(langName)需要重启 Polaris。立即重启？" : "Changing the language to \(langName) requires restarting Polaris. Restart now?"
    }
    func enterAPIKey(_ providerName: String) -> String {
        locale == .chinese ? "输入你的 \(providerName) API 密钥..." : "Enter your \(providerName) API key..."
    }
    func apiKeySaved(_ providerName: String) -> String {
        locale == .chinese ? "已保存 \(providerName) 的 API 密钥" : "API key saved for \(providerName)"
    }
}

// MARK: - View Extension for Theme

extension View {
    func withTheme() -> some View {
        self
            .preferredColorScheme(ThemeManager.shared.isDarkMode ? .dark : .light)
            .environmentObject(ThemeManager.shared)
    }
}
