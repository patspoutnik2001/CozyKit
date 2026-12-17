import SwiftUI

public struct CozyTabItem: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let tone: CozyTone

    public init(id: String? = nil, title: String, systemImage: String, tone: CozyTone = .matcha) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.tone = tone
    }
}

/// Bottom tab bar with big icon tiles. You switch the content yourself using `selection`.
public struct CozyTabBar: View {
    @Environment(\.cozyTheme) private var theme

    private let items: [CozyTabItem]
    @Binding private var selection: Int

    public init(items: [CozyTabItem], selection: Binding<Int>) {
        self.items = items
        self._selection = selection
    }

    public var body: some View {
        let palette = theme.palette
        return HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                let selected = index == selection
                let colors = palette.tone(item.tone)
                let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)

                Button {
                    selection = index
                    CozyHaptics.tap()
                } label: {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(selected ? colors.accent : palette.textSecondary)
                        .scaleEffect(selected ? 1.15 : 1)
                        .animation(CozyMotion.pop, value: selected)
                        .frame(width: 58, height: 48)
                        .background(shape.fill(selected ? colors.soft : Color.clear))
                        .overlay(shape.strokeBorder(selected ? colors.face : Color.clear, lineWidth: 2))
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(item.title))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: selection)
        .background(palette.surface.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle().fill(palette.border).frame(height: 2)
        }
    }
}
