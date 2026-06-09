import SwiftUI
import CoreData

// MARK: - Content View
// Root view with login gate, sidebar navigation, and detail area

struct ContentView: View {
    @StateObject private var auth = AuthManager.shared
    @Environment(\.managedObjectContext) private var viewContext
    @State private var selectedPlanID: UUID? = nil
    @State private var isCreatingPlan = false
    @State private var showSettings = false

    // Fetch plans
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \PlanEntity.createdAt, ascending: false)],
        animation: .default
    ) private var plans: FetchedResults<PlanEntity>

    var body: some View {
        Group {
            if !auth.isLoggedIn {
                // Login gate
                AuroraLoginView()
                    .transition(.opacity)
            } else {
                // Main app
                mainAppView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: auth.isLoggedIn)
    }

    // MARK: - Main App

    private var mainAppView: some View {
        NavigationSplitView {
            SidebarView(
                plans: Array(plans),
                selectedPlanID: $selectedPlanID,
                onCreatePlan: {
                    HapticManager.mediumTap()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        isCreatingPlan = true
                    }
                },
                onOpenSettings: {
                    HapticManager.lightTap()
                    showSettings = true
                }
            )
            .navigationSplitViewColumnWidth(min: 220, ideal: 260, max: 300)
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    AccountMenuView()
                }
            }
        } detail: {
            ZStack {
                TechBackground()

                if isCreatingPlan {
                    PlanInputView(
                        onPlanCreated: { plan in
                            // Associate plan with current user
                            plan.user = auth.currentUser
                            try? viewContext.save()
                            HapticManager.strongTap()
                            selectedPlanID = plan.id
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                isCreatingPlan = false
                            }
                        }
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                } else if let selectedID = selectedPlanID,
                          let plan = plans.first(where: { $0.id == selectedID }) {
                    PlanDetailView(plan: plan, onDelete: {
                        selectedPlanID = nil
                    })
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                } else {
                    WelcomeView(onCreatePlan: {
                        HapticManager.mediumTap()
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isCreatingPlan = true
                        }
                    })
                    .transition(.opacity)
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.85), value: isCreatingPlan)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: selectedPlanID)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .mouseTrail()
    }
}

// MARK: - Preview
#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.managedObjectContext, PersistenceController.preview.viewContext)
    }
}
#endif
