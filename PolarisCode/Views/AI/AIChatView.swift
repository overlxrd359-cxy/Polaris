import SwiftUI

// MARK: - AI Chat View
// Full chat interface with streaming, quick actions, and plan context

struct AIChatView: View {
    @StateObject private var viewModel: AIChatViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isInputFocused: Bool
    private var l10n: L10n { L10n() }

    init(plan: PlanEntity) {
        _viewModel = StateObject(wrappedValue: AIChatViewModel(plan: plan))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            chatHeader

            NeonDivider()

            // Quick actions (when not mid-conversation)
            if viewModel.messages.count <= 1 {
                quickActions
                NeonDivider(opacity: 0.3)
            }

            // Messages
            messageList

            // Error
            if let error = viewModel.errorMessage {
                errorBanner(error)
            }

            // Input bar
            inputBar
        }
        .frame(minWidth: 480, idealWidth: 550, minHeight: 500, idealHeight: 650)
        .background(TechBackground())
    }

    // MARK: - Header

    private var chatHeader: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.accentPrimary.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: "sparkle")
                    .foregroundColor(.accentPrimary)
                    .pulsingGlow(color: .accentPrimary, minRadius: 2, maxRadius: 6)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(l10n.polarisAI)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Text(viewModel.hasAPIKey ? l10n.askAboutPlanSubtitle : l10n.apiKeyRequiredSubtitle)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            HStack(spacing: 6) {
                GlowIconButton(systemImage: "trash", action: {
                    viewModel.clearChat()
                }, size: 28)

                GlowIconButton(systemImage: "xmark.circle.fill", action: {
                    dismiss()
                }, size: 28)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        VStack(spacing: 10) {
            Text(l10n.suggestedQuestions)
                .font(.caption)
                .foregroundColor(.textTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                QuickActionChip(
                    icon: "sun.max",
                    label: l10n.todayFocus,
                    action: { viewModel.askAboutToday() }
                )
                QuickActionChip(
                    icon: "forward",
                    label: l10n.nextSteps,
                    action: { viewModel.askNextSteps() }
                )
                QuickActionChip(
                    icon: "heart",
                    label: l10n.encourageMe,
                    action: { viewModel.askForEncouragement() }
                )
            }
        }
        .padding(16)
        .disabled(!viewModel.hasAPIKey || viewModel.isLoading)
        .opacity(viewModel.hasAPIKey ? 1 : 0.4)
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        AIChatBubble(message: message)
                            .id(message.id)
                    }

                    // Streaming message
                    if viewModel.isLoading && !viewModel.streamingText.isEmpty {
                        AIChatBubble(
                            message: AIChatMessage(
                                role: .assistant,
                                content: viewModel.streamingText
                            ),
                            isStreaming: true
                        )
                        .id("streaming")
                    }

                    // Loading indicator (initial)
                    if viewModel.isLoading && viewModel.streamingText.isEmpty {
                        HStack {
                            Spacer()
                            HStack(spacing: 6) {
                                ProgressView()
                                    .scaleEffect(0.7)
                                Text(l10n.thinking)
                                    .font(.caption)
                                    .foregroundColor(.textTertiary)
                            }
                            .padding(12)
                            .glass(cornerRadius: 10)
                            Spacer()
                        }
                        .id("loading")
                    }

                    // Bottom spacer for scroll
                    Color.clear.frame(height: 8)
                        .id("bottom")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .onChange(of: viewModel.streamingText) { _, _ in
                scrollToBottom(proxy: proxy)
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    scrollToBottom(proxy: proxy)
                }
            }
        }
    }

    // MARK: - Error Banner

    private func errorBanner(_ error: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.accentPink)
                .font(.caption)
            Text(error)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .lineLimit(2)
            Spacer()
            GlowIconButton(systemImage: "xmark", action: {
                viewModel.errorMessage = nil
            }, size: 20)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.accentPink.opacity(0.08))
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            NeonDivider(opacity: 0.3)

            HStack(spacing: 10) {
                TextField(l10n.askAboutPlan, text: $viewModel.inputText)
                    .textFieldStyle(.plain)
                    .font(.callout)
                    .foregroundColor(.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glass(cornerRadius: 22)
                    .focused($isInputFocused)
                    .onSubmit {
                        viewModel.sendMessage()
                    }
                    .disabled(!viewModel.hasAPIKey)

                Button(action: { viewModel.sendMessage() }) {
                    ZStack {
                        Circle()
                            .fill(viewModel.canSend ? Color.accentPrimary : Color.textTertiary.opacity(0.3))
                            .frame(width: 40, height: 40)
                        Image(systemName: viewModel.isLoading ? "stop.fill" : "arrow.up")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .shadow(
                        color: viewModel.canSend ? Color.accentPrimary.opacity(0.4) : .clear,
                        radius: 8
                    )
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canSend && !viewModel.isLoading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.themeSurface.opacity(0.8))
    }

    // MARK: - Helpers

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo("bottom", anchor: .bottom)
        }
    }
}

// MARK: - Quick Action Chip

private struct QuickActionChip: View {
    var icon: String
    var label: String
    var action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(label)
                    .font(.caption)
            }
            .foregroundColor(isHovering ? .white : .textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(isHovering ? Color.accentPrimary.opacity(0.2) : Color.white.opacity(0.04))
            }
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct AIChatView_Previews: PreviewProvider {
    static var previews: some View {
        AIChatView(plan: previewPlan())
    }

    static func previewPlan() -> PlanEntity {
        let ctx = PersistenceController.preview.viewContext
        let req = NSFetchRequest<PlanEntity>(entityName: "PlanEntity")
        return (try? ctx.fetch(req).first) ?? PlanEntity(context: ctx)
    }
}
#endif
