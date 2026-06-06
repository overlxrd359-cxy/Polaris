import SwiftUI

// MARK: - Plan Input View
// Main view for creating a new plan with AI parsing

struct PlanInputView: View {
    @StateObject private var viewModel = PlanInputViewModel()
    @Environment(\.dismiss) private var dismiss
    var onPlanCreated: ((PlanEntity) -> Void)?

    @State private var showSettings = false
    @State private var showStartDatePicker = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
                .padding(.horizontal, 24)
                .padding(.top, 16)

            NeonDivider()
                .padding(.horizontal, 24)
                .padding(.top, 12)

            ScrollView {
                VStack(spacing: 20) {
                    // Plan Name & Start Date
                    planMetadataSection

                    // Text Input Area
                    textInputSection

                    // API Key Warning
                    if !viewModel.hasAPIKey {
                        apiKeyWarning
                    }

                    // Parse Button
                    parseButton

                    // Error Display
                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    // AI Analysis Results
                    if viewModel.showAIAnalysis {
                        AIAnalysisView(
                            parsedPlan: $viewModel.parsedPlan,
                            planName: $viewModel.planName,
                            isLoading: viewModel.isLoading
                        )
                    }

                    // Save Button (shown after parsing)
                    if viewModel.parsedPlan != nil {
                        savePlanSection
                    }
                }
                .padding(24)
            }
        }
        .background(TechBackground())
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Label("New Plan", systemImage: "doc.text.below.ecg")
                .font(.title2.weight(.bold))
                .foregroundColor(.textPrimary)

            Spacer()

            GlowIconButton(systemImage: "xmark.circle.fill", action: {
                viewModel.reset()
                dismiss()
            }, size: 28)
        }
    }

    // MARK: - Plan Metadata

    private var planMetadataSection: some View {
        HStack(spacing: 16) {
            // Plan Name
            VStack(alignment: .leading, spacing: 6) {
                Text("Plan Name")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                TextField("e.g., iOS Development Roadmap", text: $viewModel.planName)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .glass(cornerRadius: 8)
                    .onChange(of: viewModel.planName) { _, _ in
                        viewModel.userEditedName = true
                    }
            }

            // Start Date
            VStack(alignment: .leading, spacing: 6) {
                Text("Start Date")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                DatePicker("", selection: $viewModel.startDate, displayedComponents: .date)
                    .datePickerStyle(.field)
                    .labelsHidden()
                    .padding(8)
                    .glass(cornerRadius: 8)
            }
            .frame(width: 160)
        }
    }

    // MARK: - Text Input

    private var textInputSection: some View {
        GlassCardWithHeader(
            title: "Your Plan",
            subtitle: "Paste your study or work plan below — the more detail, the better",
            systemImage: "text.alignleft"
        ) {
            VStack(spacing: 0) {
                TextEditor(text: $viewModel.planText)
                    .font(.system(.body, design: .default))
                    .foregroundColor(.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(8)
                    .overlay {
                        if viewModel.planText.isEmpty {
                            Text(placeholderText)
                                .font(.body)
                                .foregroundColor(.textTertiary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                .allowsHitTesting(false)
                        }
                    }

                HStack {
                    Text("\(viewModel.planText.count) characters")
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                    Spacer()
                }
                .padding(.top, 8)
            }
        }
    }

    private var placeholderText: String {
        """
        Example:

        Week 1-2: Learn Swift fundamentals — variables, optionals, closures, protocols. Complete 2 coding exercises per day.

        Week 3-4: Master SwiftUI — Views, modifiers, state management, navigation, and animations.

        Week 5: Networking with URLSession and async/await. Practice with REST APIs.

        Week 6: Core Data and data persistence, iCloud sync.

        Week 7-8: Capstone project — build a complete iOS app from scratch.
        """
    }

    // MARK: - API Key Warning

    private var apiKeyWarning: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.statusInProgress)
                .font(.title3)

            VStack(alignment: .leading, spacing: 3) {
                Text("No API Key Configured")
                    .font(.callout.weight(.medium))
                    .foregroundColor(.textPrimary)
                Text("An AI provider API key is required to parse plans.")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            GlowButton(title: "Settings", systemImage: "gear", action: {
                showSettings = true
            }, isPrimary: false)
        }
        .padding(16)
        .glass(cornerRadius: 12)
    }

    // MARK: - Parse Button

    private var parseButton: some View {
        GlowButton(
            title: viewModel.isLoading ? "Analyzing with AI..." : "Parse Plan with AI",
            systemImage: viewModel.isLoading ? "hourglass" : "sparkle",
            action: {
                Task { await viewModel.parsePlan() }
            },
            glowColor: .accentPrimary,
            isPrimary: true
        )
        .disabled(!viewModel.canParse || viewModel.isLoading)
        .opacity(viewModel.canParse ? 1 : 0.4)
    }

    // MARK: - Error Banner

    private func errorBanner(_ error: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "xmark.octagon.fill")
                .foregroundColor(.accentPink)
            Text(error)
                .font(.callout)
                .foregroundColor(.textSecondary)
            Spacer()
            GlowIconButton(systemImage: "xmark", action: {
                viewModel.errorMessage = nil
            }, size: 24)
        }
        .padding(14)
        .glass(cornerRadius: 10)
    }

    // MARK: - Save Section

    private var savePlanSection: some View {
        VStack(spacing: 12) {
            NeonDivider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ready to save?")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    Text("\(viewModel.parsedPlan?.phases.count ?? 0) phases · \(viewModel.parsedPlan?.totalDays ?? 0) days")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                GlowButton(title: "Save Plan", systemImage: "square.and.arrow.down.fill", action: {
                    let context = PersistenceController.shared.viewContext
                    let plan = viewModel.savePlan(context: context)
                    onPlanCreated?(plan)
                    viewModel.reset()
                    dismiss()
                }, glowColor: .statusCompleted)
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
struct PlanInputView_Previews: PreviewProvider {
    static var previews: some View {
        PlanInputView()
    }
}
#endif
