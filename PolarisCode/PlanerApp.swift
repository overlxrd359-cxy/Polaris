import SwiftUI

@main
struct PlanerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.viewContext)
                .preferredColorScheme(ThemeManager.shared.isDarkMode ? .dark : .light)
                .frame(minWidth: 900, minHeight: 620)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Plan") {
                    NotificationCenter.default.post(
                        name: NSNotification.Name("CreateNewPlan"),
                        object: nil
                    )
                }
                .keyboardShortcut("n", modifiers: .command)
            }

            CommandGroup(replacing: .appInfo) {
                Button("About Polaris") {
                    NSApplication.shared.orderFrontStandardAboutPanel(
                        options: [
                            .applicationName: "Polaris",
                            .applicationVersion: "v0.0.2",
                            .credits: "A study & work planning companion\n\nPowered by AI",
                        ]
                    )
                }
            }
        }
    }
}
