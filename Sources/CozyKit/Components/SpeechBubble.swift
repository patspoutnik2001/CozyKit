import SwiftUI

/// Triangle (filled) used for the tail of a speech bubble.
struct CozyBubbleTail: Shape {
    var edge: Edge

    func path(in rect: CGRect) -> Path {
        let (tip, a, b) = CozyBubbleTail.points(in: rect, edge: edge)
        var p = Path()
        p.move(to: a)
        p.addLine(to: tip)
        p.addLine(to: b)
        p.closeSubpath()
        return p
    }

    static func points(in rect: CGRect, edge: Edge) -> (CGPoint, CGPoint, CGPoint) {
        switch edge {
        case .leading:
            return (CGPoint(x: rect.minX, y: rect.midY),
                    CGPoint(x: rect.maxX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.maxY))
        case .trailing:
            return (CGPoint(x: rect.maxX, y: rect.midY),
                    CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.minX, y: rect.maxY))
        case .top:
            return (CGPoint(x: rect.midX, y: rect.minY),
                    CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY))
        case .bottom:
            return (CGPoint(x: rect.midX, y: rect.maxY),
                    CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY))
        }
    }
}

/// Only the two slanted sides of the tail, so the border does not cut across its base.
struct CozyBubbleTailOutline: Shape {
    var edge: Edge

    func path(in rect: CGRect) -> Path {
        let (tip, a, b) = CozyBubbleTail.points(in: rect, edge: edge)
        var p = Path()
        p.move(to: a)
        p.addLine(to: tip)
        p.addLine(to: b)
        return p
    }
}

/// A rounded speech bubble with a small tail. Wrap any content: text, images, buttons.
public struct CozySpeechBubble<Content: View>: View {
    @Environment(\.cozyTheme) private var theme

    private let edge: Edge
    private let tailOffset: CGFloat
    private let tone: CozyTone?
    private let content: Content

    private let tailLength: CGFloat = 12
    private let tailWidth: CGFloat = 20
    private let overlap: CGFloat = 2

    /// - Parameters:
    ///   - edge: the side of the bubble the tail sticks out of (`.leading` when Mochi is on the left).
    ///   - tailOffset: slides the tail along that side. 0 is the middle.
    ///   - tone: tints the bubble; `nil` is a plain white bubble.
    public init(edge: Edge = .leading, tailOffset: CGFloat = 0, tone: CozyTone? = nil,
                @ViewBuilder content: () -> Content) {
        self.edge = edge
        self.tailOffset = tailOffset
        self.tone = tone
        self.content = content()
    }

    private var isHorizontal: Bool { edge == .leading || edge == .trailing }

    private var overlayAlignment: Alignment {
        switch edge {
        case .leading: return .leading
        case .trailing: return .trailing
        case .top: return .top
        case .bottom: return .bottom
        }
    }

    private var reservedEdge: Edge.Set {
        switch edge {
        case .leading: return .leading
        case .trailing: return .trailing
        case .top: return .top
        case .bottom: return .bottom
        }
    }

    public var body: some View {
        let p = theme.palette
        let fill = tone.map { p.tone($0).soft } ?? p.surface
        let stroke = tone.map { p.tone($0).face } ?? p.border
        let textColor = tone.map { p.tone($0).accent } ?? p.textPrimary
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return content
            .font(CozyFont.body)
            .foregroundColor(textColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(shape.fill(fill))
            .overlay(shape.strokeBorder(stroke, lineWidth: 2))
            .overlay(alignment: overlayAlignment) {
                tail(fill: fill, stroke: stroke)
            }
            .padding(reservedEdge, tailLength)
    }

    private func tail(fill: Color, stroke: Color) -> some View {
        let length = tailLength + overlap
        let width = isHorizontal ? length : tailWidth
        let height = isHorizontal ? tailWidth : length

        // move the tail outward so only `overlap` points sit inside the bubble
        let outward: CGFloat = {
            switch edge {
            case .leading, .top: return -tailLength
            case .trailing, .bottom: return tailLength
            }
        }()

        return ZStack {
            CozyBubbleTail(edge: edge).fill(fill)
            CozyBubbleTailOutline(edge: edge)
                .stroke(stroke, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .frame(width: width, height: height)
        .offset(x: isHorizontal ? outward : tailOffset,
                y: isHorizontal ? tailOffset : outward)
        .accessibilityHidden(true)
    }
}

/// Mochi saying something. The quickest way to add a friendly tip or hint.
public struct CozyMochiSays: View {
    private let text: String
    private let mood: MochiMood
    private let tone: CozyTone?
    private let mochiSize: CGFloat

    public init(_ text: String, mood: MochiMood = .happy, tone: CozyTone? = nil, mochiSize: CGFloat = 90) {
        self.text = text
        self.mood = mood
        self.tone = tone
        self.mochiSize = mochiSize
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 0) {
            MochiView(mood: mood, size: mochiSize)
            CozySpeechBubble(edge: .leading, tone: tone) {
                Text(text)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
