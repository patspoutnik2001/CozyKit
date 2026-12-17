import SwiftUI
import CozyKit

/// First screen of the app: big Mochi, a headline and two buttons.
///
/// Copy this file into your project and change the texts, the mascot mood or the colors.
public struct CozyWelcomeScreen: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String
    private let primaryTitle: LocalizedStringKey
    private let secondaryTitle: LocalizedStringKey
    private let onPrimary: () -> Void
    private let onSecondary: () -> Void

    public init(title: String = "Learn a little every day",
                subtitle: String = "Short, playful lessons that fit into your day.",
                primaryTitle: LocalizedStringKey = "Get started",
                secondaryTitle: LocalizedStringKey = "I already have an account",
                onPrimary: @escaping () -> Void,
                onSecondary: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.primaryTitle = primaryTitle
        self.secondaryTitle = secondaryTitle
        self.onPrimary = onPrimary
        self.onSecondary = onSecondary
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 18) {
            Spacer(minLength: 0)
            MochiView(mood: .cheer, size: 230)
                .cozyAppear(offsetY: 30, scale: 0.6)
            Text(title)
                .font(CozyFont.display)
                .foregroundColor(p.textPrimary)
                .multilineTextAlignment(.center)
                .cozyAppear(delay: 0.2)
            Text(subtitle)
                .font(CozyFont.body)
                .foregroundColor(p.textSecondary)
                .multilineTextAlignment(.center)
                .cozyAppear(delay: 0.3)
            Spacer(minLength: 0)
            VStack(spacing: 6) {
                CozyButton(primaryTitle, action: onPrimary)
                CozyButton(secondaryTitle, tone: .blueberry, variant: .outline, action: onSecondary)
            }
            .cozyAppear(delay: 0.5)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cozyScreenBackground()
    }
}
