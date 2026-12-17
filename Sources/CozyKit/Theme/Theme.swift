import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public struct CozyRadius {
    public var small: CGFloat
    public var medium: CGFloat
    public var large: CGFloat

    public init(small: CGFloat = 12, medium: CGFloat = 16, large: CGFloat = 24) {
        self.small = small
        self.medium = medium
        self.large = large
    }
}

public enum CozySpacing {
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
}

/// Everything a component needs to know about how to look.
/// Swap it with `.cozyTheme(...)` to restyle a whole view tree.
public struct CozyTheme {
    public var palette: CozyPalette
    public var radius: CozyRadius

    public init(palette: CozyPalette = .cozy, radius: CozyRadius = CozyRadius()) {
        self.palette = palette
        self.radius = radius
    }

    public static let cozy = CozyTheme()
}

private struct CozyThemeKey: EnvironmentKey {
    static let defaultValue = CozyTheme.cozy
}

public extension EnvironmentValues {
    var cozyTheme: CozyTheme {
        get { self[CozyThemeKey.self] }
        set { self[CozyThemeKey.self] = newValue }
    }
}

public extension View {
    /// Apply a theme to this view and everything inside it.
    func cozyTheme(_ theme: CozyTheme) -> some View {
        environment(\.cozyTheme, theme)
    }

    /// Fills the screen with the theme's warm background.
    func cozyScreenBackground() -> some View {
        modifier(CozyScreenBackground())
    }
}

private struct CozyScreenBackground: ViewModifier {
    @Environment(\.cozyTheme) private var theme

    func body(content: Content) -> some View {
        content.background(theme.palette.background.ignoresSafeArea())
    }
}

/// Rounded, heavy type that scales with Dynamic Type.
public enum CozyFont {
    public static let display = Font.system(.largeTitle, design: .rounded, weight: .heavy)
    public static let title = Font.system(.title2, design: .rounded, weight: .heavy)
    public static let headline = Font.system(.headline, design: .rounded, weight: .bold)
    public static let body = Font.system(.body, design: .rounded, weight: .semibold)
    public static let caption = Font.system(.footnote, design: .rounded, weight: .semibold)
    public static let button = Font.system(.headline, design: .rounded, weight: .heavy)
    public static let buttonSmall = Font.system(.subheadline, design: .rounded, weight: .heavy)
    public static let stat = Font.system(.headline, design: .rounded, weight: .heavy)
}

public enum CozyHaptics {
    public static func tap() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    public static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    public static func error() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
    }
}
