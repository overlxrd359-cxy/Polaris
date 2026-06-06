import SwiftUI
import CoreData

// MARK: - Auth Manager
// Manages user authentication state, auto-login, account switching

@MainActor
final class AuthManager: ObservableObject {
    static let shared = AuthManager()

    @Published var currentUser: UserEntity?
    @Published var isLoggedIn: Bool = false
    @Published var autoLoginEnabled: Bool {
        didSet {
            UserDefaults.standard.set(autoLoginEnabled, forKey: "polaris.autoLogin")
        }
    }
    @Published var isLoading: Bool = false
    @Published var authError: String?

    private let context = PersistenceController.shared.viewContext

    private init() {
        self.autoLoginEnabled = UserDefaults.standard.bool(forKey: "polaris.autoLogin")
        tryAutoLogin()
    }

    // MARK: - Auto Login

    private func tryAutoLogin() {
        guard autoLoginEnabled else { return }

        // Check for stored credentials
        guard let savedUsername = UserDefaults.standard.string(forKey: "polaris.lastUsername"),
              let savedPassword = KeychainHelper.read(key: savedUsername),
              !savedUsername.isEmpty else {
            return
        }

        // Find user
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "username == %@", savedUsername)
        request.fetchLimit = 1

        if let user = try? context.fetch(request).first {
            self.currentUser = user
            self.isLoggedIn = true
        } else {
            // User doesn't exist yet, create on first launch
            createAndLogin(username: savedUsername, password: savedPassword)
        }
    }

    // MARK: - Login

    func login(username: String, password: String) -> Bool {
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !password.isEmpty else {
            authError = "Please enter username and password."
            return false
        }

        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)

        // Find existing user
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "username == %@", trimmedUsername)
        request.fetchLimit = 1

        if let existingUser = try? context.fetch(request).first {
            // Verify password
            if let storedPassword = KeychainHelper.read(key: trimmedUsername),
               storedPassword == password {
                completeLogin(user: existingUser, username: trimmedUsername, password: password)
                return true
            } else {
                authError = "Incorrect password."
                return false
            }
        } else {
            // New user — create account
            return register(username: trimmedUsername, password: password)
        }
    }

    // MARK: - Register

    func register(username: String, password: String) -> Bool {
        guard !username.isEmpty, !password.isEmpty else { return false }

        // Check if username exists
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "username == %@", username)
        if ((try? context.fetch(request))?.count ?? 0) > 0 {
            authError = "Username already exists."
            return false
        }

        createAndLogin(username: username, password: password)
        return true
    }

    private func createAndLogin(username: String, password: String) {
        let user = UserEntity(context: context)
        user.id = UUID()
        user.username = username
        user.displayName = username
        user.createdAt = Date()

        // Save password to Keychain
        KeychainHelper.save(key: username, value: password)

        // Save credentials for auto-login
        UserDefaults.standard.set(username, forKey: "polaris.lastUsername")

        try? context.save()
        completeLogin(user: user, username: username, password: password)
    }

    private func completeLogin(user: UserEntity, username: String, password: String) {
        self.currentUser = user
        self.isLoggedIn = true
        self.authError = nil

        if autoLoginEnabled {
            UserDefaults.standard.set(username, forKey: "polaris.lastUsername")
            KeychainHelper.save(key: username, value: password)
        }
    }

    // MARK: - Logout

    func logout() {
        if !autoLoginEnabled {
            // Clear saved credentials
            UserDefaults.standard.removeObject(forKey: "polaris.lastUsername")
            // Keep password in keychain for manual login
        }
        currentUser = nil
        isLoggedIn = false
        authError = nil
    }

    // MARK: - Switch Account

    func switchToAccount(username: String) {
        guard !username.isEmpty else { return }

        logout()

        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "username == %@", username)
        request.fetchLimit = 1

        if let user = try? context.fetch(request).first {
            currentUser = user
            isLoggedIn = true
            UserDefaults.standard.set(username, forKey: "polaris.lastUsername")
        }
    }

    // MARK: - Change Password

    func changePassword(currentPassword: String, newPassword: String) -> Bool {
        guard let username = currentUser?.username else {
            authError = "No user logged in."
            return false
        }
        guard let storedPassword = KeychainHelper.read(key: username),
              storedPassword == currentPassword else {
            authError = "Current password is incorrect."
            return false
        }
        guard !newPassword.isEmpty else {
            authError = "New password cannot be empty."
            return false
        }

        KeychainHelper.save(key: username, value: newPassword)
        authError = nil
        return true
    }

    // MARK: - Delete Account

    func deleteAccount() -> Bool {
        guard let user = currentUser else { return false }
        let username = user.username ?? ""

        // Remove password from Keychain
        KeychainHelper.delete(key: username)

        // Remove user's plans and data
        if let plans = user.plans as? Set<PlanEntity> {
            for plan in plans {
                context.delete(plan)
            }
        }

        context.delete(user)
        try? context.save()

        // Clear auto-login
        UserDefaults.standard.removeObject(forKey: "polaris.lastUsername")

        currentUser = nil
        isLoggedIn = false
        return true
    }
}
