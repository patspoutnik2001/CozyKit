import SwiftUI

public enum CozyNodeState {
    case locked, available, current, completed
}

struct CozyCircleButtonStyle: ButtonStyle {
    @Environment(\.cozyTheme) private var theme
    let face: Color
    let edge: Color
    let depth: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Circle().fill(face))
            .contentShape(Circle())
            .offset(y: configuration.isPressed ? depth : 0)
            .background(Circle().fill(edge).offset(y: depth))
            .padding(.bottom, depth)
            .animation(.spring(response: 0.18, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { CozyHaptics.tap() }
            }
    }
}

/// One round stepping stone on a learning path (lesson, chapter, challenge...).
public struct CozyPathNode: View {
    @Environment(\.cozyTheme) private var theme

    private let systemImage: String
    private let state: CozyNodeState
    private let progress: Double
    private let tone: CozyTone
    private let action: () -> Void

    private let size: CGFloat = 76
    private let depth: CGFloat = 6

    public init(systemImage: String, state: CozyNodeState, progress: Double = 0,
                tone: CozyTone = .matcha, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.state = state
        self.progress = progress
        self.tone = tone
        self.action = action
    }

    private var colors: CozyToneColors {
        switch state {
        case .locked: return theme.palette.disabled
        case .completed: return theme.palette.tone(.sunny)
        case .available, .current: return theme.palette.tone(tone)
        }
    }

    private var iconName: String {
        switch state {
        case .locked: return "lock.fill"
        case .completed: return "checkmark"
        case .available, .current: return systemImage
        }
    }

    private var stateLabel: LocalizedStringKey {
        switch state {
        case .locked: return "Locked"
        case .available: return "Available"
        case .current: return "Current"
        case .completed: return "Completed"
        }
    }

    public var body: some View {
        let c = colors
        return ZStack {
            if state == .current {
                CozyRipple(color: theme.palette.tone(.sunny).face)
                    .frame(width: size, height: size)
                    .offset(y: -depth / 2)
                CozyProgressRing(value: progress, tone: .sunny, lineWidth: 8)
                    .frame(width: size + 24, height: size + 24)
                    .offset(y: -depth / 2)
            }
            Button(action: action) {
                Image(systemName: iconName)
                    .font(.system(size: size * 0.4, weight: .heavy, design: .rounded))
                    .foregroundColor(c.onFace)
                    .frame(width: size, height: size)
            }
            .buttonStyle(CozyCircleButtonStyle(face: c.face, edge: c.depth, depth: depth))
            .disabled(state == .locked)
        }
        .frame(width: size + 24, height: size + 24 + depth)
        .accessibilityLabel(stateLabel)
    }
}

public struct CozyPathItem: Identifiable {
    public let id: String
    public let systemImage: String
    public let state: CozyNodeState
    public let progress: Double
    public let tone: CozyTone

    public init(id: String, systemImage: String, state: CozyNodeState,
                progress: Double = 0, tone: CozyTone = .matcha) {
        self.id = id
        self.systemImage = systemImage
        self.state = state
        self.progress = progress
        self.tone = tone
    }
}

/// A winding vertical path of nodes (the classic gamified learning map).
public struct CozyLessonPath: View {
    private let items: [CozyPathItem]
    private let onSelect: (CozyPathItem) -> Void

    private let wiggle: [CGFloat] = [0, 44, 66, 44, 0, -44, -66, -44]

    public init(items: [CozyPathItem], onSelect: @escaping (CozyPathItem) -> Void) {
        self.items = items
        self.onSelect = onSelect
    }

    public var body: some View {
        VStack(spacing: 14) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                CozyPathNode(systemImage: item.systemImage, state: item.state,
                             progress: item.progress, tone: item.tone) {
                    onSelect(item)
                }
                .offset(x: wiggle[index % wiggle.count])
            }
        }
        .frame(maxWidth: .infinity)
    }
}
