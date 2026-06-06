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

    private var locale: AppLocale { ThemeManager.shared.locale }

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

    // MARK: - AI
    var aiChat: String { locale == .chinese ? "AI 对话" : "AI Chat" }
    var todayFocus: String { locale == .chinese ? "今日重点" : "Today's focus" }
    var nextSteps: String { locale == .chinese ? "下一步" : "Next steps" }
    var encourageMe: String { locale == .chinese ? "鼓励一下" : "Encourage me" }
    var askAboutPlan: String { locale == .chinese ? "问问你的计划..." : "Ask about your plan..." }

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
}

// MARK: - View Extension for Theme

extension View {
    func withTheme() -> some View {
        self
            .preferredColorScheme(ThemeManager.shared.isDarkMode ? .dark : .light)
            .environmentObject(ThemeManager.shared)
    }
}
