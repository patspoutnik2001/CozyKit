import SwiftUI

/// Round, chunky icon button (back buttons, close buttons, small actions).
/// Neutral by default; pass a `tone` to color it.
public struct CozyIconButton: View {
    @Environment(\.cozyTheme) private var theme

    private let systemImage: String
    private let label: LocalizedStringKey
    private let tone: CozyTone?
    private let size: CGFloat
    private let action: () -> Void

    /// - Parameter label: spoken by VoiceOver, for example "Back".
    public init(systemImage: String, label: LocalizedStringKey, tone: CozyTone? = nil,
                size: CGFloat = 40, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.label = label
        self.tone = tone
        self.size = size
        self.action = action
    }

    public var body: some View {
        let p = theme.palette
        let colors = tone.map { p.tone($0) }
        let face = colors?.face ?? p.surfaceAlt
        let edge = colors?.depth ?? p.borderDepth
        let ink = colors?.onFace ?? p.textSecondary

        return Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.42, weight: .heavy, design: .rounded))
                .foregroundColor(ink)
                .frame(width: size, height: size)
        }
        .buttonStyle(CozyCircleButtonStyle(face: face, edge: edge, depth: 3))
        .accessibilityLabel(label)
    }
}

/// Top bar with an optional back button, a centered title and room for actions on the right.
public struct CozyNavigationBar<Trailing: View>: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String?
    private let onBack: (() -> Void)?
    private let trailing: Trailing

    /// - Parameters:
    ///   - onBack: shows a back button when set.
    ///   - trailing: views on the right, for example `CozyStatPill.streak(7)`.
    public init(_ title: String, subtitle: String? = nil, onBack: (() -> Void)? = nil,
                @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
        self.trailing = trailing()
    }

    public var body: some View {
        let p = theme.palette

        return ZStack {
            VStack(spacing: 1) {
                Text(title)
                    .font(CozyFont.title)
                    .foregroundColor(p.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 56)

            HStack(spacing: 8) {
                if let onBack {
                    CozyIconButton(systemImage: "chevron.left", label: "Back", action: onBack)
                }
                Spacer(minLength: 0)
                trailing
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(p.background.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) {
            Rectangle().fill(p.border).frame(height: 2)
        }
    }
}

public extension CozyNavigationBar where Trailing == EmptyView {
    /// Navigation bar without anything on the right.
    @_disfavoredOverload
    init(_ title: String, subtitle: String? = nil, onBack: (() -> Void)? = nil) {
        self.init(title, subtitle: subtitle, onBack: onBack) { EmptyView() }
    }
}
