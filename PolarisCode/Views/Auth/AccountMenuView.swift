import SwiftUI

// MARK: - Account Menu View
// Top-right account button with popover for account management

struct AccountMenuView: View {
    @StateObject private var auth = AuthManager.shared
    @State private var showPopover = false
    @State private var showChangePassword = false
    @State private var showSwitchAccount = false
    @State private var showDeleteConfirm = false
    private var l10n: L10n { L10n() }

    var body: some View {
        Button(action: { showPopover.toggle() }) {
            HStack(spacing: 8) {
                // Avatar circle
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.accentPrimary, .accentCyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 28, height: 28)

                    Text(avatarInitial)
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                }

                Text(auth.currentUser?.displayName ?? auth.currentUser?.username ?? l10n.user)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)

                Image(systemName: "chevron.down")
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .glass(cornerRadius: 20, padding: 0)
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showPopover, arrowEdge: .bottom) {
            accountPopoverContent
        }
        .sheet(isPresented: $showChangePassword) {
            ChangePasswordView()
        }
        .sheet(isPresented: $showSwitchAccount) {
            SwitchAccountView()
        }
        .alert(l10n.deleteAccount, isPresented: $showDeleteConfirm) {
            Button(l10n.cancel, role: .cancel) {}
            Button(l10n.deleteForever, role: .destructive) {
                _ = auth.deleteAccount()
            }
        } message: {
            Text(l10n.deleteAccountConfirm)
        }
    }

    // MARK: - Avatar Initial

    private var avatarInitial: String {
        let name = auth.currentUser?.displayName ?? auth.currentUser?.username ?? l10n.user
        return String(name.prefix(1)).uppercased()
    }

    // MARK: - Popover Content

    private var accountPopoverContent: some View {
        VStack(spacing: 0) {
            // User info header
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.accentPrimary, .accentCyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)

                    Text(avatarInitial)
                        .font(.title3.weight(.bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 16)

                Text(auth.currentUser?.displayName ?? l10n.user)
                    .font(.headline)
                    .foregroundColor(.textPrimary)

                Text("@\(auth.currentUser?.username ?? "unknown")")
                    .font(.caption)
                    .foregroundColor(.textSecondary)

                Text(l10n.memberSince(auth.currentUser?.createdAt?.formatted(date: .abbreviated, time: .omitted) ?? ""))
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
            .padding(.bottom, 16)

            NeonDivider()
                .padding(.horizontal, 16)

            // Menu items
            VStack(spacing: 2) {
                MenuItem(icon: "arrow.left.arrow.right", label: l10n.switchAccount, action: {
                    showPopover = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showSwitchAccount = true
                    }
                })

                MenuItem(icon: "key", label: l10n.changePassword, action: {
                    showPopover = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showChangePassword = true
                    }
                })

                MenuItem(icon: "rectangle.portrait.and.arrow.right", label: l10n.signOut, action: {
                    showPopover = false
                    auth.logout()
                }, isDestructive: false)

                MenuItem(icon: "trash", label: l10n.deleteAccount, action: {
                    showPopover = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showDeleteConfirm = true
                    }
                }, isDestructive: true)
            }
            .padding(.vertical, 8)
        }
        .frame(width: 260)
        .background(TechBackground())
    }
}

// MARK: - Menu Item

private struct MenuItem: View {
    var icon: String
    var label: String
    var action: () -> Void
    var isDestructive: Bool = false

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.callout)
                    .foregroundColor(isDestructive ? .accentPink : .textSecondary)
                    .frame(width: 20)

                Text(label)
                    .font(.callout)
                    .foregroundColor(isDestructive ? .accentPink : .textPrimary)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isHovering ? Color.white.opacity(0.04) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Change Password View

struct ChangePasswordView: View {
    @StateObject private var auth = AuthManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var localError: String?
    @State private var showSuccess = false
    private var l10n: L10n { L10n() }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(l10n.changePassword)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                GlowIconButton(systemImage: "xmark.circle.fill", action: { dismiss() }, size: 28)
            }
            .padding(24)

            NeonDivider()

            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.currentPassword).font(.caption).foregroundColor(.textSecondary)
                    SecureField(l10n.enterCurrentPassword, text: $currentPassword)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.newPassword).font(.caption).foregroundColor(.textSecondary)
                    SecureField(l10n.enterNewPassword, text: $newPassword)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.confirmNewPassword).font(.caption).foregroundColor(.textSecondary)
                    SecureField(l10n.reenterNewPassword, text: $confirmPassword)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                if let error = localError ?? auth.authError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.accentPink)
                }

                if showSuccess {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.statusCompleted)
                        Text(l10n.passwordChanged).foregroundColor(.textSecondary)
                    }
                    .font(.caption)
                }

                GlowButton(title: l10n.updatePassword, systemImage: "key", action: {
                    handleChange()
                }, glowColor: .accentPrimary)
            }
            .padding(24)
        }
        .frame(width: 400)
        .background(TechBackground())
    }

    private func handleChange() {
        guard newPassword == confirmPassword else {
            localError = l10n.passwordsDontMatch
            return
        }
        if auth.changePassword(currentPassword: currentPassword, newPassword: newPassword) {
            showSuccess = true
            HapticManager.strongTap()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
        } else {
            localError = auth.authError
        }
    }
}

// MARK: - Switch Account View

struct SwitchAccountView: View {
    @StateObject private var auth = AuthManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var switchUsername = ""
    @State private var switchPassword = ""
    private var l10n: L10n { L10n() }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(l10n.switchAccount)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                GlowIconButton(systemImage: "xmark.circle.fill", action: { dismiss() }, size: 28)
            }
            .padding(24)

            NeonDivider()

            VStack(spacing: 16) {
                Text(l10n.enterCredentialsPrompt)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.username).font(.caption).foregroundColor(.textSecondary)
                    TextField(l10n.username, text: $switchUsername)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.password).font(.caption).foregroundColor(.textSecondary)
                    SecureField(l10n.password, text: $switchPassword)
                        .textFieldStyle(.plain)
                        .padding(10)
                        .glass(cornerRadius: 8)
                }

                if let error = auth.authError {
                    Text(error).font(.caption).foregroundColor(.accentPink)
                }

                GlowButton(title: l10n.switchButton, systemImage: "arrow.left.arrow.right", action: {
                    if auth.login(username: switchUsername, password: switchPassword) {
                        HapticManager.strongTap()
                        dismiss()
                    }
                }, glowColor: .accentPrimary)
            }
            .padding(24)
        }
        .frame(width: 400)
        .background(TechBackground())
    }
}

// MARK: - Preview
#if DEBUG
struct AccountMenuView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            TechBackground()
            HStack {
                Spacer()
                AccountMenuView()
            }
            .padding(20)
        }
        .frame(width: 300, height: 200)
    }
}
#endif
