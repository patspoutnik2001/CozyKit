import SwiftUI

/// A tactile container: soft border and a thick bottom edge.
public struct CozyCard<Content: View>: View {
    @Environment(\.cozyTheme) private var theme

    private let tone: CozyTone?
    private let padding: CGFloat
    private let content: Content

    public init(tone: CozyTone? = nil, padding: CGFloat = CozySpacing.lg,
                @ViewBuilder content: () -> Content) {
        self.tone = tone
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        let palette = theme.palette
        let shape = RoundedRectangle(cornerRadius: theme.radius.large, style: .continuous)
        let fill = tone.map { palette.tone($0).soft } ?? palette.surface
        let stroke = tone.map { palette.tone($0).face } ?? palette.border
        let edge = tone.map { palette.tone($0).depth } ?? palette.borderDepth

        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(fill))
            .overlay(shape.strokeBorder(stroke, lineWidth: 2))
            .background(shape.fill(edge).offset(y: 4))
            .padding(.bottom, 4)
    }
}

/// Small colored pill for tags, filters and categories.
public struct CozyChip: View {
    @Environment(\.cozyTheme) private var theme

    private let title: String
    private let systemImage: String?
    private let tone: CozyTone
    private let isSelected: Bool
    private let action: (() -> Void)?

    public init(_ title: String, systemImage: String? = nil, tone: CozyTone = .blueberry,
                isSelected: Bool = true, action: (() -> Void)? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.tone = tone
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        if let action {
            Button(action: action) { chip }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            chip
        }
    }

    private var chip: some View {
        let palette = theme.palette
        let colors = palette.tone(tone)
        return HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
            }
            Text(title)
        }
        .font(CozyFont.caption.weight(.heavy))
        .foregroundColor(isSelected ? colors.accent : palette.textSecondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Capsule().fill(isSelected ? colors.soft : palette.surface))
        .overlay(Capsule().strokeBorder(isSelected ? colors.face : palette.border, lineWidth: 2))
        .animation(CozyMotion.snappy, value: isSelected)
    }
}

/// Round avatar with initials.
public struct CozyAvatar: View {
    @Environment(\.cozyTheme) private var theme

    private let initials: String
    private let tone: CozyTone
    private let size: CGFloat

    public init(initials: String, tone: CozyTone = .lavender, size: CGFloat = 56) {
        self.initials = initials
        self.tone = tone
        self.size = size
    }

    public var body: some View {
        let colors = theme.palette.tone(tone)
        return Text(initials.prefix(2).uppercased())
            .font(.system(size: size * 0.38, weight: .heavy, design: .rounded))
            .foregroundColor(colors.onFace)
            .frame(width: size, height: size)
            .background(Circle().fill(colors.face))
            .overlay(Circle().strokeBorder(colors.depth, lineWidth: max(2, size * 0.05)))
            .accessibilityLabel(Text(initials))
    }
}
