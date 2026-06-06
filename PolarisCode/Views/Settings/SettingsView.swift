import SwiftUI

// MARK: - Settings View
// API key configuration for AI providers

struct SettingsView: View {
    @StateObject private var configManager = AIConfigManager.shared
    @StateObject private var theme = ThemeManager.shared
    @State private var selectedProvider: AIProvider = .openai
    @State private var showingKeyAlert = false
    @State private var showLanguageRestartAlert = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Label("Settings", systemImage: "gear")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                GlowIconButton(systemImage: "xmark.circle.fill", action: {
                    dismiss()
                }, size: 28)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 12)

            NeonDivider()
                .padding(.horizontal, 24)

            ScrollView {
                VStack(spacing: 24) {
                    // Theme & Language
                    appearanceSection
                        .padding(.top, 8)

                    // Aurora toggle
                    auroraSection

                    // Provider Picker
                    providerPicker

                    // API Key Section
                    apiKeySection

                    // Auto Advance
                    autoAdvanceSection

                    // Model Settings
                    modelSection

                    // Security Note
                    securityNote
                }
                .padding(24)
            }
        }
        .frame(width: 480, height: 500)
        .background(TechBackground())
        .alert("Restart Required", isPresented: $showLanguageRestartAlert) {
            Button("Cancel", role: .cancel) {
                theme.cancelLanguageChange()
            }
            Button("Restart Now") {
                theme.applyLanguageChange()
            }
        } message: {
            let langName = theme.pendingLocale == .chinese ? "中文" : "English"
            Text("Changing the language to \(langName) requires restarting Polaris. Restart now?")
        }
    }

    // MARK: - Appearance

    private var appearanceSection: some View {
        GlassCard {
            VStack(spacing: 14) {
                // Dark/Light toggle
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.isDarkMode ? Color.accentPrimary.opacity(0.15) : Color.accentCyan.opacity(0.15))
                            .frame(width: 36, height: 36)
                        Image(systemName: theme.isDarkMode ? "moon.stars.fill" : "sun.max.fill")
                            .foregroundColor(theme.isDarkMode ? .accentPrimary : .accentCyan)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(theme.isDarkMode ? "Dark Mode" : "Light Mode")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.textPrimary)
                        Text(theme.isDarkMode ? "Elegant dark theme with glow effects" : "Clean light theme with soft colors")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: $theme.isDarkMode)
                        .toggleStyle(.switch)
                        .labelsHidden()
                }

                NeonDivider(opacity: 0.3)

                // Language picker
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.accentGreen.opacity(0.15))
                            .frame(width: 36, height: 36)
                        Image(systemName: "globe")
                            .foregroundColor(.accentGreen)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Language")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.textPrimary)
                        Text("Choose your preferred language")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    Spacer()
                    Picker("", selection: Binding(
                        get: { theme.locale },
                        set: { newLocale in
                            guard newLocale != theme.locale else { return }
                            theme.confirmLanguageChange(to: newLocale)
                            showLanguageRestartAlert = true
                        }
                    )) {
                        ForEach(AppLocale.allCases, id: \.self) { locale in
                            Text(locale.displayName).tag(locale)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 130)
                }
            }
        }
    }

    // MARK: - Aurora Effect Toggle

    private var auroraSection: some View {
        GlassCard {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.glowPurple.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: "sparkles")
                        .font(.callout)
                        .foregroundColor(.glowPurple)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Aurora & Meteor Effects")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.textPrimary)
                    Text("Dynamic background effects (dark mode only)")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Toggle("", isOn: $theme.showAuroraEffect)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(!theme.isDarkMode)
            }
        }
    }

    // MARK: - Provider Picker

    private var providerPicker: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("AI Provider")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                HStack(spacing: 10) {
                    ForEach(AIProvider.allCases, id: \.self) { provider in
                        ProviderButton(
                            provider: provider,
                            isSelected: selectedProvider == provider,
                            action: {
                                selectedProvider = provider
                                configManager.config.activeProvider = provider
                            }
                        )
                    }
                }
            }
        }
    }

    // MARK: - API Key Section

    private var apiKeySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("API Key")
                        .font(.headline)
                        .foregroundColor(.textPrimary)

                    Spacer()

                    HStack(spacing: 4) {
                        Circle()
                            .fill(hasKeyForCurrentProvider ? Color.statusCompleted : Color.statusPending)
                            .frame(width: 6, height: 6)
                        Text(hasKeyForCurrentProvider ? "Configured" : "Not configured")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }

                HStack(spacing: 8) {
                    SecureField("Enter your \(selectedProvider.displayName) API key...", text: keyBinding)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                        .font(.system(.body, design: .monospaced))

                    GlowButton(title: "Save", systemImage: "checkmark", action: {
                        showingKeyAlert = true
                    }, glowColor: .accentPrimary)

                    GlowButton(title: "Clear", action: {
                        setKeyForCurrentProvider("")
                    }, isPrimary: false)
                }

                if showingKeyAlert {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.statusCompleted)
                        Text("API key saved for \(selectedProvider.displayName)")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation { showingKeyAlert = false }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Auto-Advance Toggle

    private var autoAdvanceSection: some View {
        GlassCard {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.accentCyan.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: "forward.frame.fill")
                        .font(.callout)
                        .foregroundColor(.accentCyan)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("AI Auto-Advance Progress")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.textPrimary)
                    Text("AI analyzes each daily log and automatically updates per-phase progress")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Toggle("", isOn: $configManager.config.autoAdvanceProgress)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }
        }
    }

    // MARK: - Model Section

    private var modelSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Model")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                HStack {
                    TextField(selectedProvider.defaultModel, text: modelBinding)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)

                    GlowButton(title: "Reset", action: {
                        setModelForCurrentProvider(selectedProvider.defaultModel)
                    }, isPrimary: false)
                }

                Text("Custom Base URL (optional)")
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                TextField(selectedProvider.defaultBaseURL, text: $configManager.config.customBaseURL)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .glass(cornerRadius: 8)
                    .font(.system(.caption, design: .monospaced))
            }
        }
    }

    // MARK: - Security Note

    private var securityNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield.fill")
                .foregroundColor(.accentPrimary)
                .font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text("Your API keys are stored securely on your device")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)
                Text("Keys are sent directly to the AI provider and are never shared with third parties.")
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
        }
        .padding(16)
        .glass(cornerRadius: 12)
    }

    // MARK: - Helpers

    private var hasKeyForCurrentProvider: Bool {
        switch selectedProvider {
        case .openai: return !configManager.config.openaiKey.isEmpty
        case .gemini: return !configManager.config.geminiKey.isEmpty
        case .deepseek: return !configManager.config.deepseekKey.isEmpty
        }
    }

    private var keyBinding: Binding<String> {
        Binding(
            get: {
                switch selectedProvider {
                case .openai: return configManager.config.openaiKey
                case .gemini: return configManager.config.geminiKey
                case .deepseek: return configManager.config.deepseekKey
                }
            },
            set: { setKeyForCurrentProvider($0) }
        )
    }

    private var modelBinding: Binding<String> {
        Binding(
            get: {
                switch selectedProvider {
                case .openai: return configManager.config.openaiModel
                case .gemini: return configManager.config.geminiModel
                case .deepseek: return configManager.config.deepseekModel
                }
            },
            set: { setModelForCurrentProvider($0) }
        )
    }

    private func setKeyForCurrentProvider(_ key: String) {
        configManager.setKey(for: selectedProvider, key: key)
    }

    private func setModelForCurrentProvider(_ model: String) {
        configManager.setModel(for: selectedProvider, model: model)
    }
}

// MARK: - Provider Button

private struct ProviderButton: View {
    let provider: AIProvider
    let isSelected: Bool
    let action: () -> Void

    var icon: String {
        switch provider {
        case .openai: return "brain.head.profile"
        case .gemini: return "sparkles"
        case .deepseek: return "wave.3.right"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(provider.displayName)
                    .font(.caption.weight(.medium))
            }
            .foregroundColor(isSelected ? .white : .textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.accentPrimary.opacity(0.25))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.accentPrimary.opacity(0.5), lineWidth: 1)
                        }
                } else {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.ultraThinMaterial)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#if DEBUG
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
#endif
