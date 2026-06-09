import SwiftUI

// MARK: - Plan Edit View
// Sheet for editing an existing plan — manual or AI-assisted

struct PlanEditView: View {
    @ObservedObject var plan: PlanEntity
    @StateObject private var viewModel: PlanEditViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext

    @State private var editMode: EditMode = .manual
    @State private var showDeleteAlert = false
    @State private var deleteIndex: Int = 0

    private var l10n: L10n { L10n() }

    enum EditMode: String, CaseIterable {
        case manual
        case ai
    }

    init(plan: PlanEntity) {
        self.plan = plan
        _viewModel = StateObject(wrappedValue: PlanEditViewModel(plan: plan))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            NeonDivider()

            // Mode picker
            modePicker
                .padding(.horizontal, 24)
                .padding(.top, 12)

            NeonDivider(opacity: 0.3)
                .padding(.horizontal, 24)
                .padding(.top, 12)

            // Content
            ScrollView {
                VStack(spacing: 20) {
                    switch editMode {
                    case .manual:
                        manualEditContent
                    case .ai:
                        aiEditContent
                    }
                }
                .padding(24)
            }
        }
        .frame(minWidth: 520, idealWidth: 580, minHeight: 560, idealHeight: 640)
        .background(TechBackground())
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Label(l10n.editPlan, systemImage: "pencil.and.list.clipboard")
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
    }

    // MARK: - Mode Picker

    private var modePicker: some View {
        Picker("", selection: $editMode) {
            Text(l10n.manualEdit).tag(EditMode.manual)
            Text(l10n.aiEdit).tag(EditMode.ai)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }

    // MARK: - Manual Edit Content

    private var manualEditContent: some View {
        VStack(spacing: 20) {
            // Plan metadata
            planMetadataSection

            // Phases header
            phasesHeader

            // Phases list
            ForEach(Array(viewModel.editablePhases.enumerated()), id: \.element.id) { index, _ in
                editablePhaseCard(at: index)
            }

            // Add phase button
            addPhaseButton

            // Save button
            saveChangesButton
        }
    }

    // MARK: - Plan Metadata

    private var planMetadataSection: some View {
        GlassCard {
            VStack(spacing: 14) {
                // Plan Name
                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.planName)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.textSecondary)
                    TextField("", text: $viewModel.planName)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                // Start Date
                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.startDate)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.textSecondary)
                    DatePicker("", selection: $viewModel.startDate, displayedComponents: .date)
                        .datePickerStyle(.field)
                        .labelsHidden()
                }
            }
        }
    }

    // MARK: - Phases Header

    private var phasesHeader: some View {
        HStack {
            Label(l10n.phases, systemImage: "list.bullet.indent")
                .font(.headline)
                .foregroundColor(.textPrimary)

            Spacer()

            Text(l10n.replacedPhasesCount(viewModel.editablePhases.count))
                .font(.caption)
                .foregroundColor(.textTertiary)

            GlowButton(title: l10n.addPhase, systemImage: "plus", action: {
                withAnimation(.spring(response: 0.4)) {
                    viewModel.addPhase()
                }
            }, isPrimary: false)
        }
    }

    // MARK: - Editable Phase Card

    private func editablePhaseCard(at index: Int) -> some View {
        let binding = Binding(
            get: { viewModel.editablePhases[index] },
            set: { viewModel.editablePhases[index] = $0 }
        )

        return GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                // Phase header with index + delete
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.accentPrimary.opacity(0.2))
                            .frame(width: 28, height: 28)
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.accentPrimary)
                    }

                    Text(l10n.phases)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textTertiary)

                    Spacer()

                    Button(action: {
                        deleteIndex = index
                        showDeleteAlert = true
                    }) {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundColor(.accentPink)
                    }
                    .buttonStyle(.plain)
                }

                // Title
                VStack(alignment: .leading, spacing: 4) {
                    Text(l10n.phaseTitleLabel)
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                    TextField("", text: Binding(
                        get: { binding.wrappedValue.title },
                        set: { newValue in
                            var updated = binding.wrappedValue
                            updated.title = newValue
                            viewModel.editablePhases[index] = updated
                        }
                    ))
                    .textFieldStyle(.plain)
                    .padding(8)
                    .glass(cornerRadius: 6)
                }

                // Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(l10n.phaseDescLabel)
                        .font(.caption2)
                        .foregroundColor(.textTertiary)
                    TextEditor(text: Binding(
                        get: { binding.wrappedValue.description },
                        set: { newValue in
                            var updated = binding.wrappedValue
                            updated.description = newValue
                            viewModel.editablePhases[index] = updated
                        }
                    ))
                    .font(.callout)
                    .foregroundColor(.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(height: 60)
                    .padding(6)
                    .background(Color.white.opacity(0.03))
                    .cornerRadius(6)
                }

                // Day range
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(l10n.phaseDayStartLabel)
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                        TextField("", value: Binding(
                            get: { binding.wrappedValue.dayStart },
                            set: { newValue in
                                var updated = binding.wrappedValue
                                updated.dayStart = max(1, newValue)
                                viewModel.editablePhases[index] = updated
                            }
                        ), format: .number)
                        .textFieldStyle(.plain)
                        .padding(8)
                        .glass(cornerRadius: 6)
                        .frame(width: 80)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(l10n.phaseDayEndLabel)
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                        TextField("", value: Binding(
                            get: { binding.wrappedValue.dayEnd },
                            set: { newValue in
                                var updated = binding.wrappedValue
                                updated.dayEnd = max(updated.dayStart, newValue)
                                viewModel.editablePhases[index] = updated
                            }
                        ), format: .number)
                        .textFieldStyle(.plain)
                        .padding(8)
                        .glass(cornerRadius: 6)
                        .frame(width: 80)
                    }

                    Spacer()

                    // Duration display
                    let d = binding.wrappedValue.dayEnd - binding.wrappedValue.dayStart + 1
                    Text(l10n.durationDays(d))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.accentCyan)
                }
            }
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    // MARK: - Add Phase Button

    private var addPhaseButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.4)) {
                viewModel.addPhase()
            }
        }) {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.callout)
                Text(l10n.addPhase)
                    .font(.callout.weight(.medium))
            }
            .foregroundColor(.accentPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .glass(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Save Changes Button

    private var saveChangesButton: some View {
        VStack(spacing: 12) {
            NeonDivider()

            GlowButton(
                title: l10n.saveChanges,
                systemImage: "checkmark.circle.fill",
                action: {
                    viewModel.renumberPhases()
                    viewModel.saveManualEdits(plan: plan, context: viewContext)
                    HapticManager.strongTap()
                    dismiss()
                },
                glowColor: .statusCompleted,
                isPrimary: true
            )
            .disabled(viewModel.editablePhases.isEmpty)
        }
    }

    // MARK: - AI Edit Content

    private var aiEditContent: some View {
        VStack(spacing: 20) {
            // Sub-mode picker
            Picker("", selection: $viewModel.aiEditMode) {
                Text(l10n.modifyInstructions).tag(PlanEditViewModel.AIEditMode.instructions)
                Text(l10n.reparseNewPlan).tag(PlanEditViewModel.AIEditMode.reparse)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            switch viewModel.aiEditMode {
            case .instructions:
                instructionsMode
            case .reparse:
                reparseMode
            }

            // API Key warning
            if !viewModel.hasAPIKey {
                apiKeyWarning
            }

            // AI Result
            if viewModel.showAIAnalysis {
                AIAnalysisView(
                    parsedPlan: $viewModel.aiParsedPlan,
                    planName: $viewModel.planName,
                    isLoading: viewModel.isLoading
                )
            }

            // Error
            if let error = viewModel.errorMessage {
                errorBanner(error)
            }

            // Apply button (when AI result is available)
            if viewModel.aiParsedPlan != nil {
                applyAIButton
            }
        }
    }

    // MARK: - Instructions Mode

    private var instructionsMode: some View {
        VStack(spacing: 12) {
            GlassCardWithHeader(
                title: l10n.modifyInstructions,
                subtitle: l10n.describeChanges,
                systemImage: "text.bubble"
            ) {
                VStack(spacing: 12) {
                    TextEditor(text: $viewModel.instructionsText)
                        .font(.callout)
                        .foregroundColor(.textPrimary)
                        .scrollContentBackground(.hidden)
                        .frame(height: 120)
                        .padding(8)
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(8)
                        .overlay {
                            if viewModel.instructionsText.isEmpty {
                                Text(l10n.describeChanges)
                                    .font(.callout)
                                    .foregroundColor(.textTertiary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 14)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                    .allowsHitTesting(false)
                            }
                        }

                    GlowButton(
                        title: viewModel.isLoading ? l10n.analyzingPlanBtn : l10n.analyzeChanges,
                        systemImage: "sparkle",
                        action: {
                            Task { await viewModel.modifyWithAI() }
                        },
                        glowColor: .accentPrimary,
                        isPrimary: true
                    )
                    .disabled(!viewModel.canModifyWithAI || viewModel.isLoading)
                    .opacity(viewModel.canModifyWithAI ? 1 : 0.4)
                }
            }
        }
    }

    // MARK: - Reparse Mode

    private var reparseMode: some View {
        VStack(spacing: 12) {
            GlassCardWithHeader(
                title: l10n.reparseNewPlan,
                subtitle: l10n.pastePlanHint,
                systemImage: "doc.text"
            ) {
                VStack(spacing: 12) {
                    TextEditor(text: $viewModel.newPlanText)
                        .font(.callout)
                        .foregroundColor(.textPrimary)
                        .scrollContentBackground(.hidden)
                        .frame(height: 180)
                        .padding(8)
                        .background(Color.white.opacity(0.03))
                        .cornerRadius(8)
                        .overlay {
                            if viewModel.newPlanText.isEmpty {
                                Text(l10n.pasteNewPlan)
                                    .font(.callout)
                                    .foregroundColor(.textTertiary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 14)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                    .allowsHitTesting(false)
                            }
                        }

                    HStack {
                        Text(l10n.charactersCount(viewModel.newPlanText.count))
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                        Spacer()
                    }

                    GlowButton(
                        title: viewModel.isLoading ? l10n.analyzingPlanBtn : l10n.parsePlanBtn,
                        systemImage: "sparkle",
                        action: {
                            Task { await viewModel.reparseNewPlan() }
                        },
                        glowColor: .accentPrimary,
                        isPrimary: true
                    )
                    .disabled(!viewModel.canReparseNewPlan || viewModel.isLoading)
                    .opacity(viewModel.canReparseNewPlan ? 1 : 0.4)
                }
            }
        }
    }

    // MARK: - API Key Warning

    private var apiKeyWarning: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.statusInProgress)
                .font(.title3)

            VStack(alignment: .leading, spacing: 3) {
                Text(l10n.noAPIKeyTitle)
                    .font(.callout.weight(.medium))
                    .foregroundColor(.textPrimary)
                Text(l10n.apiKeyRequiredMsg)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .glass(cornerRadius: 12)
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

    // MARK: - Apply AI Button

    private var applyAIButton: some View {
        VStack(spacing: 12) {
            NeonDivider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(l10n.readyToSave)
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    Text(l10n.replacedPhasesCount(viewModel.aiParsedPlan?.phases.count ?? 0))
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                GlowButton(title: l10n.applyChanges, systemImage: "checkmark.circle.fill", action: {
                    viewModel.applyAIChanges(plan: plan, context: viewContext)
                    HapticManager.strongTap()
                    dismiss()
                }, glowColor: .statusCompleted)
            }
        }
    }
}
