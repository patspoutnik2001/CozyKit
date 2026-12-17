import SwiftUI
import CozyKit

private struct CozyAuthHeader: View {
    @Environment(\.cozyTheme) private var theme

    let title: String
    let subtitle: String
    let mood: MochiMood

    var body: some View {
        VStack(spacing: 8) {
            MochiView(mood: mood, size: 110)
            Text(title)
                .font(CozyFont.display)
                .foregroundColor(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(CozyFont.body)
                .foregroundColor(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

private struct CozyOrDivider: View {
    @Environment(\.cozyTheme) private var theme

    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(theme.palette.border).frame(height: 2)
            Text("or")
                .font(CozyFont.caption.weight(.heavy))
                .foregroundColor(theme.palette.textSecondary)
            Rectangle().fill(theme.palette.border).frame(height: 2)
        }
    }
}

private struct CozySocialButtons: View {
    let onSocial: (String) -> Void

    var body: some View {
        VStack(spacing: 6) {
            CozyButton("Continue with Apple", systemImage: "apple.logo", tone: .neutral, variant: .outline) {
                onSocial("Apple")
            }
            CozyButton("Continue with Google", systemImage: "g.circle.fill", tone: .neutral, variant: .outline) {
                onSocial("Google")
            }
        }
    }
}

private struct CozySwitchRow: View {
    @Environment(\.cozyTheme) private var theme

    let question: String
    let actionTitle: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(question)
                .font(CozyFont.body)
                .foregroundColor(theme.palette.textSecondary)
            Button(action: action) {
                Text(actionTitle)
                    .font(CozyFont.headline)
                    .foregroundColor(theme.palette.tone(.blueberry).accent)
            }
            .buttonStyle(.plain)
        }
    }
}

/// Email and password login with friendly validation, a loading button and optional social buttons.
///
/// The screen only validates the form; **you** do the real login in `onLogin` and pass
/// `isLoading` / `errorMessage` back in.
public struct CozyLoginScreen: View {
    @State private var email = ""
    @State private var password = ""
    @State private var attempted = false

    private let isLoading: Bool
    private let errorMessage: String?
    private let onLogin: (_ email: String, _ password: String) -> Void
    private let onForgotPassword: (() -> Void)?
    private let onSocial: ((String) -> Void)?
    private let onSwitchToSignUp: () -> Void

    public init(isLoading: Bool = false,
                errorMessage: String? = nil,
                onLogin: @escaping (_ email: String, _ password: String) -> Void,
                onForgotPassword: (() -> Void)? = nil,
                onSocial: ((String) -> Void)? = nil,
                onSwitchToSignUp: @escaping () -> Void) {
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.onLogin = onLogin
        self.onForgotPassword = onForgotPassword
        self.onSocial = onSocial
        self.onSwitchToSignUp = onSwitchToSignUp
    }

    private var emailError: String? {
        attempted && !CozyFormValidation.isValidEmail(email) ? "Enter a valid email address" : nil
    }

    private var passwordError: String? {
        attempted && !CozyFormValidation.isValidPassword(password) ? "At least 6 characters" : nil
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CozyAuthHeader(title: "Welcome back", subtitle: "Log in to keep your streak going.",
                               mood: .happy)

                VStack(spacing: 14) {
                    CozyTextField("Email", text: $email, systemImage: "envelope.fill", error: emailError)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    CozyTextField("Password", text: $password, systemImage: "lock.fill",
                                  isSecure: true, error: passwordError)
                }

                if let onForgotPassword {
                    Button("Forgot password?", action: onForgotPassword)
                        .font(CozyFont.buttonSmall)
                        .foregroundColor(.secondary)
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }

                if let errorMessage {
                    CozyMochiSays(errorMessage, mood: .sad, tone: .berry, mochiSize: 70)
                }

                CozyButton("Log in", isLoading: isLoading) { submit() }

                if let onSocial {
                    CozyOrDivider()
                    CozySocialButtons(onSocial: onSocial)
                }

                CozySwitchRow(question: "New here?", actionTitle: "Create account", action: onSwitchToSignUp)
                    .padding(.top, 4)
            }
            .padding(24)
        }
        .cozyScreenBackground()
    }

    private func submit() {
        attempted = true
        guard CozyFormValidation.isValidEmail(email),
              CozyFormValidation.isValidPassword(password) else {
            CozyHaptics.error()
            return
        }
        onLogin(email.trimmingCharacters(in: .whitespacesAndNewlines), password)
    }
}

/// Name, email and password sign-up with a terms checkbox.
public struct CozySignUpScreen: View {
    @Environment(\.cozyTheme) private var theme
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var agreed = false
    @State private var attempted = false

    private let isLoading: Bool
    private let errorMessage: String?
    private let onSignUp: (_ name: String, _ email: String, _ password: String) -> Void
    private let onSocial: ((String) -> Void)?
    private let onSwitchToLogin: () -> Void

    public init(isLoading: Bool = false,
                errorMessage: String? = nil,
                onSignUp: @escaping (_ name: String, _ email: String, _ password: String) -> Void,
                onSocial: ((String) -> Void)? = nil,
                onSwitchToLogin: @escaping () -> Void) {
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.onSignUp = onSignUp
        self.onSocial = onSocial
        self.onSwitchToLogin = onSwitchToLogin
    }

    private var nameError: String? {
        attempted && !CozyFormValidation.isValidName(name) ? "Tell us your name" : nil
    }

    private var emailError: String? {
        attempted && !CozyFormValidation.isValidEmail(email) ? "Enter a valid email address" : nil
    }

    private var passwordError: String? {
        attempted && !CozyFormValidation.isValidPassword(password) ? "At least 6 characters" : nil
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CozyAuthHeader(title: "Create your account", subtitle: "It takes less than a minute.",
                               mood: .cheer)

                VStack(spacing: 14) {
                    CozyTextField("Your name", text: $name, systemImage: "person.fill", error: nameError)
                    CozyTextField("Email", text: $email, systemImage: "envelope.fill", error: emailError)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    CozyTextField("Password", text: $password, systemImage: "lock.fill",
                                  isSecure: true, error: passwordError)
                }

                VStack(alignment: .leading, spacing: 6) {
                    CozyCheckbox(isOn: $agreed, label: "I agree to the terms and privacy policy")
                    if attempted && !agreed {
                        Label("Please accept the terms to continue", systemImage: "exclamationmark.circle.fill")
                            .font(CozyFont.caption)
                            .foregroundColor(theme.palette.tone(.berry).accent)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let errorMessage {
                    CozyMochiSays(errorMessage, mood: .sad, tone: .berry, mochiSize: 70)
                }

                CozyButton("Create account", isLoading: isLoading) { submit() }

                if let onSocial {
                    CozyOrDivider()
                    CozySocialButtons(onSocial: onSocial)
                }

                CozySwitchRow(question: "Already have an account?", actionTitle: "Log in",
                              action: onSwitchToLogin)
                    .padding(.top, 4)
            }
            .padding(24)
        }
        .cozyScreenBackground()
    }

    private func submit() {
        attempted = true
        guard CozyFormValidation.isValidName(name),
              CozyFormValidation.isValidEmail(email),
              CozyFormValidation.isValidPassword(password),
              agreed else {
            CozyHaptics.error()
            return
        }
        onSignUp(name.trimmingCharacters(in: .whitespacesAndNewlines),
                 email.trimmingCharacters(in: .whitespacesAndNewlines), password)
    }
}
