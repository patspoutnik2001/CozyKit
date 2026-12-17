import SwiftUI
import CozyKit

/// Settings screen: grouped rows with toggles, a language row and log out / delete dialogs.
public struct CozySettingsScreen: View {
    @Environment(\.cozyTheme) private var theme
    @State private var showLogout = false
    @State private var showDelete = false

    @Binding private var settings: CozySettingsModel

    private let appVersion: String
    private let onBack: () -> Void
    private let onLanguage: (() -> Void)?
    private let onLogout: () -> Void
    private let onDeleteAccount: () -> Void

    public init(settings: Binding<CozySettingsModel>,
                appVersion: String = "1.0.0",
                onBack: @escaping () -> Void,
                onLanguage: (() -> Void)? = nil,
                onLogout: @escaping () -> Void,
                onDeleteAccount: @escaping () -> Void) {
        self._settings = settings
        self.appVersion = appVersion
        self.onBack = onBack
        self.onLanguage = onLanguage
        self.onLogout = onLogout
        self.onDeleteAccount = onDeleteAccount
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            CozyNavigationBar("Settings", onBack: onBack)

            ScrollView {
                VStack(spacing: 24) {
                    CozyListSection("Preferences") {
                        CozyListRow("Language", systemImage: "globe", tone: .blueberry,
                                    action: { onLanguage?() }) {
                            CozyRowValue(settings.language)
                            CozyRowChevron()
                        }
                        CozyListDivider()
                        CozyListRow("Daily reminders", subtitle: "A friendly nudge to practice",
                                    systemImage: "bell.fill", tone: .peach) {
                            Toggle("", isOn: $settings.dailyReminders)
                                .toggleStyle(.cozy(tone: .peach))
                                .accessibilityLabel("Daily reminders")
                        }
                        CozyListDivider()
                        CozyListRow("Sound effects", systemImage: "speaker.wave.2.fill", tone: .lavender) {
                            Toggle("", isOn: $settings.soundEffects)
                                .toggleStyle(.cozy(tone: .lavender))
                                .accessibilityLabel("Sound effects")
                        }
                        CozyListDivider()
                        CozyListRow("Haptics", systemImage: "hand.tap.fill", tone: .matcha) {
                            Toggle("", isOn: $settings.haptics)
                                .toggleStyle(.cozy(tone: .matcha))
                                .accessibilityLabel("Haptics")
                        }
                    }

                    CozyListSection("Support") {
                        CozyListRow("Help center", systemImage: "questionmark.circle.fill", tone: .sunny,
                                    action: {}) {
                            CozyRowChevron()
                        }
                        CozyListDivider()
                        CozyListRow("Privacy policy", systemImage: "lock.shield.fill", tone: .blueberry,
                                    action: {}) {
                            CozyRowChevron()
                        }
                    }

                    CozyListSection("Account") {
                        CozyListRow("Log out", systemImage: "rectangle.portrait.and.arrow.right",
                                    tone: .neutral, action: { showLogout = true })
                        CozyListDivider()
                        CozyListRow("Delete account", systemImage: "trash.fill", tone: .berry,
                                    action: { showDelete = true })
                    }

                    Text("Version \(appVersion)")
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                }
                .padding(20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
        .cozyDialog(isPresented: $showLogout, mood: .thinking, title: "Log out?",
                    message: "You can log back in any time.", confirmTitle: "Log out",
                    confirmTone: .blueberry, cancelTitle: "Cancel", onConfirm: onLogout)
        .cozyDialog(isPresented: $showDelete, mood: .sad, title: "Delete account?",
                    message: "This removes your progress for good.", confirmTitle: "Delete",
                    confirmTone: .berry, cancelTitle: "Keep my account", onConfirm: onDeleteAccount)
    }
}
