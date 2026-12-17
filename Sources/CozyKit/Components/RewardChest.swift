import SwiftUI

private struct CozyChestPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1, anchor: .bottom)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// A treasure chest drawn with shapes. It floats while closed; tap it and the lid pops open,
/// a golden glow appears, sparkles burst and the reward floats up.
///
/// You own the state: pass `isOpen` and set it to `true` in `action`.
public struct CozyRewardChest: View {
    @Environment(\.cozyTheme) private var theme

    private let isOpen: Bool
    private let reward: String
    private let rewardImage: String
    private let tone: CozyTone
    private let size: CGFloat
    private let action: () -> Void

    /// - Parameters:
    ///   - reward: text on the reward pill, for example "+50".
    ///   - rewardImage: SF Symbol next to the reward text.
    public init(isOpen: Bool, reward: String, rewardImage: String = "diamond.fill",
                tone: CozyTone = .peach, size: CGFloat = 150, action: @escaping () -> Void) {
        self.isOpen = isOpen
        self.reward = reward
        self.rewardImage = rewardImage
        self.tone = tone
        self.size = size
        self.action = action
    }

    public var body: some View {
        Button(action: action) { chest }
            .buttonStyle(CozyChestPressStyle())
            .accessibilityLabel(isOpen ? Text("Reward chest, opened") : Text("Reward chest, tap to open"))
            .onChange(of: isOpen) { opened in
                if opened { CozyHaptics.success() }
            }
    }

    private func bands(_ color: Color) -> some View {
        HStack(spacing: 0) {
            Spacer().frame(width: size * 0.16)
            Rectangle().fill(color).frame(width: size * 0.1)
            Spacer()
            Rectangle().fill(color).frame(width: size * 0.1)
            Spacer().frame(width: size * 0.16)
        }
    }

    private var chest: some View {
        let p = theme.palette
        let wood = p.tone(tone)
        let gold = p.tone(.sunny)
        let s = size
        let baseHeight = s * 0.52
        let lidHeight = s * 0.34
        let baseShape = RoundedRectangle(cornerRadius: s * 0.09, style: .continuous)
        let lidShape = CozyTopRoundedShape(radius: s * 0.34)

        return ZStack(alignment: .bottom) {
            // golden glow behind the chest
            Circle()
                .fill(RadialGradient(colors: [gold.face.opacity(0.85), gold.face.opacity(0)],
                                     center: .center, startRadius: 0, endRadius: s * 0.65))
                .frame(width: s * 1.4, height: s * 1.4)
                .offset(y: -s * 0.2)
                .scaleEffect(isOpen ? 1 : 0.2)
                .opacity(isOpen ? 1 : 0)

            // base
            ZStack(alignment: .top) {
                baseShape.fill(wood.face)
                bands(gold.face)
                baseShape
                    .fill(Color.black.opacity(0.4))
                    .frame(width: s * 0.84, height: s * 0.1)
                    .padding(.top, s * 0.015)
                    .opacity(isOpen ? 1 : 0)
                RoundedRectangle(cornerRadius: s * 0.04, style: .continuous)
                    .fill(gold.face)
                    .overlay(Circle().fill(gold.onFace).frame(width: s * 0.06, height: s * 0.06))
                    .frame(width: s * 0.2, height: s * 0.22)
                    .padding(.top, baseHeight * 0.14)
            }
            .clipShape(baseShape)
            .frame(width: s, height: baseHeight)
            .background(baseShape.fill(wood.depth).offset(y: s * 0.04))

            // lid, hinged at the left corner
            ZStack(alignment: .bottom) {
                lidShape.fill(wood.face)
                bands(gold.face).mask(lidShape)
                Rectangle().fill(wood.depth).frame(height: s * 0.035)
            }
            .frame(width: s * 1.04, height: lidHeight)
            .rotationEffect(.degrees(isOpen ? -30 : 0), anchor: .bottomLeading)
            .offset(x: isOpen ? -s * 0.04 : 0, y: -(baseHeight - s * 0.02))

            // reward
            if isOpen {
                HStack(spacing: 6) {
                    Image(systemName: rewardImage)
                    Text(reward)
                }
                .font(CozyFont.headline)
                .foregroundColor(gold.onFace)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(gold.face))
                .background(Capsule().fill(gold.depth).offset(y: 3))
                .cozyFloat(distance: 4, duration: 1.2)
                .offset(y: -(baseHeight + lidHeight * 0.55))
                .transition(.scale(scale: 0.3).combined(with: .opacity))
            }
        }
        .frame(width: s * 1.4, height: s * 1.5, alignment: .bottom)
        .animation(CozyMotion.pop, value: isOpen)
        .cozyFloat(distance: 4, duration: 1.4, isActive: !isOpen)
        .overlay(alignment: .bottom) {
            CozySparkleBurst(trigger: isOpen, radius: s * 0.75)
                .offset(y: -baseHeight)
        }
    }
}
