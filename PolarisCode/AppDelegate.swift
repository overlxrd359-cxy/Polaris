import SwiftUI
import AppKit

// MARK: - App Delegate
// Handles window styling, titlebar customization, and global appearance

final class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureWindows()
    }

    private func configureWindows() {
        // Apply styling to all windows
        NSApplication.shared.windows.forEach { window in
            styleWindow(window)
        }

        // Observe new windows
        NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let window = notification.object as? NSWindow else { return }
            self?.styleWindow(window)
        }
    }

    private func styleWindow(_ window: NSWindow) {
        // Transparent titlebar for glass-morphism integration
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true

        // Follow theme setting
        let isDark = ThemeManager.shared.isDarkMode
        window.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)

        // Remove titlebar separator
        window.titlebarSeparatorStyle = .none

        // Adaptive background
        window.backgroundColor = isDark
            ? NSColor(red: 0.04, green: 0.04, blue: 0.05, alpha: 0.95)
            : NSColor(red: 0.95, green: 0.96, blue: 0.97, alpha: 0.98)

        // Window level and collection behavior
        window.collectionBehavior = [.fullScreenPrimary]

        // Blur the toolbar area
        if let toolbarView = window.standardWindowButton(.closeButton)?.superview?.superview {
            toolbarView.wantsLayer = true
            toolbarView.layer?.backgroundColor = NSColor.clear.cgColor
        }
    }
}

// MARK: - Custom Window Representable (for finer control)
struct WindowAccessor: NSViewRepresentable {
    var callback: (NSWindow?) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            callback(view.window)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

extension View {
    /// Access the underlying NSWindow for custom styling
    func withWindow(_ callback: @escaping (NSWindow?) -> Void) -> some View {
        background(WindowAccessor(callback: callback))
    }
}
