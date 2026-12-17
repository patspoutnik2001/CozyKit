import SwiftUI

public enum MochiMood: CaseIterable {
    case happy, cheer, sad, sleepy, thinking

    public var displayName: String {
        switch self {
        case .happy: return "Happy"
        case .cheer: return "Cheer"
        case .sad: return "Sad"
        case .sleepy: return "Sleepy"
        case .thinking: return "Thinking"
        }
    }
}

/// An arc used for closed eyes and smiles.
/// `bulgeUp == true` draws "^", `false` draws a smile-shaped curve.
struct MochiArc: Shape {
    var bulgeUp: Bool

    func path(in rect: CGRect) -> Path {
        var p = Path()
        if bulgeUp {
            p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY),
                           control: CGPoint(x: rect.midX, y: rect.minY - rect.height))
        } else {
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                           control: CGPoint(x: rect.midX, y: rect.maxY + rect.height))
        }
        return p
    }
}

/// Open, happy mouth (a half moon).
struct MochiOpenMouth: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY),
                       control: CGPoint(x: rect.midX, y: rect.minY + rect.height * 2))
        p.closeSubpath()
        return p
    }
}

/// Mochi, the built-in mascot. A round little creature drawn entirely with SwiftUI shapes,
/// so it scales perfectly, follows the theme, and needs no image assets.
public struct MochiView: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bob = false
    @State private var isBlinking = false

    private let mood: MochiMood
    private let size: CGFloat
    private let tone: CozyTone
    private let animated: Bool

    private let ink = Color(hex: 0x3B2F40)
    private let mouthDark = Color(hex: 0x5B2A3C)
    private let earInner = Color(hex: 0xFFC9D2)

    public init(mood: MochiMood = .happy, size: CGFloat = 140, tone: CozyTone = .peach,
                animated: Bool = true) {
        self.mood = mood
        self.size = size
        self.tone = tone
        self.animated = animated
    }

    private var shouldAnimate: Bool { animated && !reduceMotion }

    public var body: some View {
        let s = size
        let c = theme.palette.tone(tone)
        let cheering = mood == .cheer
        let armAngle: Double = cheering ? -28 : 14
        let armInset: CGFloat = cheering ? 0.09 : 0.1
        let armY: CGFloat = cheering ? 0.46 : 0.66

        return ZStack {
            // ground shadow
            Ellipse()
                .fill(Color.black.opacity(0.08))
                .frame(width: s * 0.62, height: s * 0.07)
                .position(x: s * 0.5, y: s * 0.95)

            ZStack {
              Group {
                // ears
                ear(c, s).position(x: s * 0.24, y: s * 0.2)
                ear(c, s).position(x: s * 0.76, y: s * 0.2)

                // arms
                arm(c, s).rotationEffect(.degrees(armAngle))
                    .position(x: s * armInset, y: s * armY)
                arm(c, s).rotationEffect(.degrees(-armAngle))
                    .position(x: s * (1 - armInset), y: s * armY)

              }
              Group {
                // body (depth first, then face)
                Ellipse().fill(c.depth)
                    .frame(width: s * 0.86, height: s * 0.8)
                    .position(x: s * 0.5, y: s * 0.6)
                Ellipse().fill(c.face)
                    .frame(width: s * 0.86, height: s * 0.8)
                    .position(x: s * 0.5, y: s * 0.56)

                // belly + shine
                Ellipse().fill(Color.white.opacity(0.45))
                    .frame(width: s * 0.5, height: s * 0.32)
                    .position(x: s * 0.5, y: s * 0.74)
                Ellipse().fill(Color.white.opacity(0.28))
                    .frame(width: s * 0.2, height: s * 0.09)
                    .rotationEffect(.degrees(-22))
                    .position(x: s * 0.28, y: s * 0.3)

              }
              Group {
                // cheeks
                Circle().fill(theme.palette.tone(.berry).face.opacity(0.45))
                    .frame(width: s * 0.12, height: s * 0.12)
                    .position(x: s * 0.25, y: s * 0.6)
                Circle().fill(theme.palette.tone(.berry).face.opacity(0.45))
                    .frame(width: s * 0.12, height: s * 0.12)
                    .position(x: s * 0.75, y: s * 0.6)

                // eyes
                ForEach([0.36, 0.64], id: \.self) { x in
                    eye(s).position(x: s * x, y: s * 0.47)
                }
                if mood == .sad {
                    Capsule().fill(ink).frame(width: s * 0.1, height: s * 0.022)
                        .rotationEffect(.degrees(-18)).position(x: s * 0.36, y: s * 0.37)
                    Capsule().fill(ink).frame(width: s * 0.1, height: s * 0.022)
                        .rotationEffect(.degrees(18)).position(x: s * 0.64, y: s * 0.37)
                }

                mouth(s).position(x: s * 0.5, y: s * 0.6)
              }
            }
            .offset(y: bobOffset(s))

            extras(s)
        }
        .frame(width: s, height: s)
        .animation(shouldAnimate ? bobAnimation : nil, value: bob)
        .onAppear { if shouldAnimate { bob = true } }
        .task { await blinkForever() }
        .cozyPop(trigger: mood, amount: 1.08)
        .accessibilityElement()
        .accessibilityLabel(Text("Mochi the mascot, \(mood.displayName)"))
        .accessibilityAddTraits(.isImage)
    }

    // MARK: animation

    /// Mochi blinks every few seconds (only moods with open eyes show it).
    private func blinkForever() async {
        guard shouldAnimate else { return }
        while !Task.isCancelled {
            let pause = UInt64.random(in: 2_200_000_000...4_800_000_000)
            try? await Task.sleep(nanoseconds: pause)
            isBlinking = true
            try? await Task.sleep(nanoseconds: 140_000_000)
            isBlinking = false
        }
    }

    private var bobAnimation: Animation {
        .easeInOut(duration: mood == .cheer ? 0.35 : 1.4).repeatForever(autoreverses: true)
    }

    private func bobOffset(_ s: CGFloat) -> CGFloat {
        guard shouldAnimate else { return 0 }
        switch mood {
        case .cheer: return bob ? -s * 0.06 : 0
        case .sleepy: return bob ? s * 0.012 : 0
        default: return bob ? -s * 0.015 : s * 0.01
        }
    }

    // MARK: parts

    private func ear(_ c: CozyToneColors, _ s: CGFloat) -> some View {
        ZStack {
            Circle().fill(c.depth).frame(width: s * 0.27, height: s * 0.27).offset(y: s * 0.012)
            Circle().fill(c.face).frame(width: s * 0.27, height: s * 0.27)
            Circle().fill(earInner).frame(width: s * 0.13, height: s * 0.13).offset(y: s * 0.015)
        }
    }

    private func arm(_ c: CozyToneColors, _ s: CGFloat) -> some View {
        Capsule().fill(c.face)
            .overlay(Capsule().strokeBorder(c.depth, lineWidth: max(1.5, s * 0.012)))
            .frame(width: s * 0.15, height: s * 0.3)
    }

    @ViewBuilder
    private func eye(_ s: CGFloat) -> some View {
        switch mood {
        case .cheer:
            MochiArc(bulgeUp: true)
                .stroke(ink, style: StrokeStyle(lineWidth: s * 0.035, lineCap: .round))
                .frame(width: s * 0.11, height: s * 0.035)
        case .sleepy:
            MochiArc(bulgeUp: false)
                .stroke(ink, style: StrokeStyle(lineWidth: s * 0.032, lineCap: .round))
                .frame(width: s * 0.11, height: s * 0.03)
        default:
            ZStack {
                Ellipse().fill(ink).frame(width: s * 0.095, height: s * 0.125)
                Circle().fill(Color.white).frame(width: s * 0.04, height: s * 0.04)
                    .offset(x: -s * 0.012, y: -s * 0.03)
            }
            .scaleEffect(x: 1, y: isBlinking ? 0.08 : 1)
            .animation(.easeInOut(duration: 0.07), value: isBlinking)
            .offset(x: mood == .thinking ? s * 0.02 : 0, y: mood == .thinking ? -s * 0.02 : 0)
        }
    }

    @ViewBuilder
    private func mouth(_ s: CGFloat) -> some View {
        switch mood {
        case .happy:
            MochiArc(bulgeUp: false)
                .stroke(ink, style: StrokeStyle(lineWidth: s * 0.03, lineCap: .round))
                .frame(width: s * 0.15, height: s * 0.04)
        case .cheer:
            ZStack(alignment: .bottom) {
                MochiOpenMouth().fill(mouthDark)
                Ellipse().fill(theme.palette.tone(.berry).face)
                    .frame(width: s * 0.09, height: s * 0.05)
                    .offset(y: s * 0.012)
            }
            .frame(width: s * 0.18, height: s * 0.085)
            .clipShape(MochiOpenMouth())
        case .sad:
            MochiArc(bulgeUp: true)
                .stroke(ink, style: StrokeStyle(lineWidth: s * 0.03, lineCap: .round))
                .frame(width: s * 0.11, height: s * 0.03)
                .offset(y: s * 0.015)
        case .sleepy:
            Ellipse().fill(mouthDark).frame(width: s * 0.05, height: s * 0.06)
        case .thinking:
            Capsule().fill(ink).frame(width: s * 0.085, height: s * 0.025)
                .rotationEffect(.degrees(-8)).offset(x: s * 0.02)
        }
    }

    @ViewBuilder
    private func extras(_ s: CGFloat) -> some View {
        switch mood {
        case .sleepy:
            Text("z")
                .font(.system(size: s * 0.16, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.tone(.blueberry).face)
                .position(x: s * 0.84, y: s * (bob ? 0.12 : 0.17))
            Text("z")
                .font(.system(size: s * 0.11, weight: .heavy, design: .rounded))
                .foregroundColor(theme.palette.tone(.blueberry).face)
                .position(x: s * 0.94, y: s * (bob ? 0.02 : 0.07))
        case .thinking:
            Circle().fill(theme.palette.surfaceAlt).frame(width: s * 0.05, height: s * 0.05)
                .position(x: s * 0.86, y: s * 0.26)
            Circle().fill(theme.palette.surfaceAlt).frame(width: s * 0.08, height: s * 0.08)
                .position(x: s * 0.91, y: s * 0.15)
        default:
            EmptyView()
        }
    }
}
