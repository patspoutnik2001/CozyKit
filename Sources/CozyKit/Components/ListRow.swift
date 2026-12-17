import SwiftUI

/// Tiny gray chevron for the right side of a tappable row.
public struct CozyRowChevron: View {
    @Environment(\.cozyTheme) private var theme

    public init() {}

    public var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundColor(theme.palette.textSecondary)
            .accessibilityHidden(true)
    }
}

/// Secondary value text for the right side of a row, for example "English".
public struct CozyRowValue: View {
    @Environment(\.cozyTheme) private var theme

    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(CozyFont.body)
            .foregroundColor(theme.palette.textSecondary)
    }
}

/// Thin line between rows inside a `CozyListSection`.
public struct CozyListDivider: View {
    @Environment(\.cozyTheme) private var theme

    private let leadingInset: CGFloat

    /// - Parameter leadingInset: 70 lines up with the text of a row that has an icon.
    public init(leadingInset: CGFloat = 70) {
        self.leadingInset = leadingInset
    }

    public var body: some View {
        Rectangle()
            .fill(theme.palette.border)
            .frame(height: 2)
            .padding(.leading, leadingInset)
    }
}

/// A settings-style row: colored icon tile, title, optional subtitle and a trailing accessory.
///
/// ```swift
/// CozyListRow("Language", systemImage: "globe", action: { }) {
///     CozyRowValue("English")
///     CozyRowChevron()
/// }
/// ```
public struct CozyListRow<Trailing: View>: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let subtitle: String?
    private let systemImage: String?
    private let tone: CozyTone
    private let action: (() -> Void)?
    private let trailing: Trailing

    /// - Parameter action: makes the whole row tappable. Leave it `nil` for rows with a toggle.
    public init(_ title: String, subtitle: String? = nil, systemImage: String? = nil,
                tone: CozyTone = .blueberry, action: (() -> Void)? = nil,
                @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tone = tone
        self.action = action
        self.trailing = trailing()
    }

    public var body: some View {
        if let action {
            Button(action: action) { rowContent }
                .buttonStyle(CozyRowButtonStyle())
        } else {
            rowContent
        }
    }

    private var rowContent: some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let tile = RoundedRectangle(cornerRadius: 12, style: .continuous)

        return HStack(spacing: 14) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .foregroundColor(colors.onFace)
                    .frame(width: 40, height: 40)
                    .background(tile.fill(colors.face))
                    .background(tile.fill(colors.depth).offset(y: 3))
                    .padding(.bottom, 3)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(CozyFont.headline)
                    .foregroundColor(p.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(CozyFont.caption)
                        .foregroundColor(p.textSecondary)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

public extension CozyListRow where Trailing == EmptyView {
    /// Row without a trailing accessory.
    @_disfavoredOverload
    init(_ title: String, subtitle: String? = nil, systemImage: String? = nil,
         tone: CozyTone = .blueberry, action: (() -> Void)? = nil) {
        self.init(title, subtitle: subtitle, systemImage: systemImage, tone: tone, action: action) {
            EmptyView()
        }
    }
}

struct CozyRowButtonStyle: ButtonStyle {
    @Environment(\.cozyTheme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? theme.palette.surfaceAlt : Color.clear)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Groups rows in one rounded card with an optional small title above it.
public struct CozyListSection<Content: View>: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String?
    private let content: Content

    public init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title.uppercased())
                    .font(CozyFont.caption.weight(.heavy))
                    .foregroundColor(theme.palette.textSecondary)
                    .padding(.horizontal, 6)
                    .accessibilityAddTraits(.isHeader)
            }
            CozyCard(padding: 0) {
                VStack(spacing: 0) {
                    content
                }
                .clipShape(RoundedRectangle(cornerRadius: theme.radius.large - 2, style: .continuous))
            }
        }
    }
}
