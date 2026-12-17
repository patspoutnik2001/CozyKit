import SwiftUI

// MARK: - Motion tokens

/// The springs the whole kit uses, so everything moves with the same "feel".
public enum CozyMotion {
    /// Bouncy overshoot: pops, celebrations, selections.
    public static let pop = Animation.spring(response: 0.32, dampingFraction: 0.55)
    /// Quick and tidy: toggles, chips, state changes.
    public static let snappy = Animation.spring(response: 0.28, dampingFraction: 0.78)
    /// Slow and soft: sheets, banners, month changes.
    public static let gentle = Animation.spring(response: 0.5, dampingFraction: 0.85)
}

// MARK: - Public modifiers

public extension View {
    /// Pops the view in (fade, slide up, scale) when it first appears.
    /// Give each item a bigger `delay` to stagger a list: `.cozyAppear(delay: Double(index) * 0.08)`.
    func cozyAppear(delay: Double = 0, offsetY: CGFloat = 14, scale: CGFloat = 0.92) -> some View {
        modifier(CozyAppearModifier(delay: delay, offsetY: offsetY, scale: scale))
    }

    /// Shakes sideways when `when` becomes `true` (wrong answer, invalid form...).
    func cozyShake(when isActive: Bool) -> some View {
        modifier(CozyShakeModifier(isActive: isActive))
    }

    /// Quick bounce every time `trigger` changes (score went up, item added...).
    func cozyPop<Trigger: Equatable>(trigger: Trigger, amount: CGFloat = 1.15) -> some View {
        modifier(CozyPopModifier(trigger: trigger, amount: amount))
    }

    /// Gentle breathing loop.
    func cozyPulse(scale: CGFloat = 1.06, duration: Double = 1.0, isActive: Bool = true) -> some View {
        modifier(CozyPulseModifier(scale: scale, duration: duration, isActive: isActive))
    }

    /// Gentle up-and-down floating loop.
    func cozyFloat(distance: CGFloat = 6, duration: Double = 1.6, isActive: Bool = true) -> some View {
        modifier(CozyFloatModifier(distance: distance, duration: duration, isActive: isActive))
    }

    /// A soft light sweep across the view (loading skeletons, "new" highlights).
    func cozyShimmer(isActive: Bool = true) -> some View {
        modifier(CozyShimmerModifier(isActive: isActive))
    }
}

// MARK: - Appear

private struct CozyAppearModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    let delay: Double
    let offsetY: CGFloat
    let scale: CGFloat

    func body(content: Content) -> some View {
        let shown = visible || reduceMotion
        return content
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown ? 1 : scale)
            .offset(y: shown ? 0 : offsetY)
            .onAppear {
                guard !visible else { return }
                withAnimation(CozyMotion.pop.delay(delay)) { visible = true }
            }
    }
}

// MARK: - Shake

struct CozyShakeEffect: GeometryEffect {
    var travel: CGFloat = 9
    var shakes: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let x = travel * sin(animatableData * CGFloat.pi * shakes * 2)
        return ProjectionTransform(CGAffineTransform(translationX: x, y: 0))
    }
}

private struct CozyShakeModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var count: CGFloat = 0

    let isActive: Bool

    func body(content: Content) -> some View {
        content
            .modifier(CozyShakeEffect(animatableData: count))
            .onChange(of: isActive) { active in
                guard active, !reduceMotion else { return }
                withAnimation(.easeOut(duration: 0.5)) { count += 1 }
            }
    }
}

// MARK: - Pop

private struct CozyPopModifier<Trigger: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scale: CGFloat = 1

    let trigger: Trigger
    let amount: CGFloat

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: trigger) { _ in
                guard !reduceMotion else { return }
                withAnimation(CozyMotion.pop) { scale = amount }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                    withAnimation(CozyMotion.pop) { scale = 1 }
                }
            }
    }
}

// MARK: - Pulse / Float

private struct CozyPulseModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var on = false

    let scale: CGFloat
    let duration: Double
    let isActive: Bool

    func body(content: Content) -> some View {
        let running = isActive && !reduceMotion
        let active = on && running
        let loop: Animation = running
            ? Animation.easeInOut(duration: duration).repeatForever(autoreverses: true)
            : Animation.default
        return content
            .scaleEffect(active ? scale : 1)
            .animation(loop, value: active)
            .onAppear { on = true }
    }
}

private struct CozyFloatModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var on = false

    let distance: CGFloat
    let duration: Double
    let isActive: Bool

    func body(content: Content) -> some View {
        let running = isActive && !reduceMotion
        let active = on && running
        let loop: Animation = running
            ? Animation.easeInOut(duration: duration).repeatForever(autoreverses: true)
            : Animation.default
        return content
            .offset(y: active ? -distance : 0)
            .animation(loop, value: active)
            .onAppear { on = true }
    }
}

// MARK: - Shimmer

private struct CozyShimmerSweep: View {
    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            LinearGradient(colors: [Color.white.opacity(0), Color.white.opacity(0.55), Color.white.opacity(0)],
                           startPoint: .leading, endPoint: .trailing)
                .frame(width: geo.size.width * 0.55)
                .offset(x: phase * geo.size.width)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                phase = 1.5
            }
        }
    }
}

private struct CozyShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let isActive: Bool

    func body(content: Content) -> some View {
        content.overlay {
            if isActive && !reduceMotion {
                CozyShimmerSweep()
                    .mask(content)
                    .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Sparkle burst

/// A little ring of stars that bursts out when `trigger` turns `true`. Put it on top of
/// whatever just succeeded. It is invisible the rest of the time and ignores touches.
public struct CozySparkleBurst: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    @State private var isShowing = false

    private let trigger: Bool
    private let count: Int
    private let radius: CGFloat

    public init(trigger: Bool, count: Int = 8, radius: CGFloat = 38) {
        self.trigger = trigger
        self.count = max(count, 3)
        self.radius = radius
    }

    public var body: some View {
        let tones: [CozyTone] = [.sunny, .peach, .berry, .blueberry]
        return ZStack {
            ForEach(0..<count, id: \.self) { index in
                let angle = Double(index) / Double(count) * 2 * Double.pi
                Image(systemName: "star.fill")
                    .font(.system(size: index.isMultiple(of: 2) ? 12 : 8, weight: .heavy))
                    .foregroundColor(theme.palette.tone(tones[index % tones.count]).face)
                    .scaleEffect(1 - progress * 0.4)
                    .rotationEffect(.degrees(Double(progress) * 120))
                    .offset(x: CGFloat(cos(angle)) * radius * progress,
                            y: CGFloat(sin(angle)) * radius * progress)
                    .opacity(isShowing ? Double(1 - progress) : 0)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onChange(of: trigger) { fired in
            guard fired, !reduceMotion else { return }
            progress = 0
            isShowing = true
            withAnimation(.easeOut(duration: 0.65)) { progress = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                isShowing = false
                progress = 0   // reset so the next burst animates from the start again
            }
        }
    }
}

// MARK: - Loader & skeleton

/// Three bouncing dots. Use it for "loading" moments.
public struct CozyLoader: View {
    @Environment(\.cozyTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    private let tone: CozyTone
    private let color: Color?
    private let size: CGFloat

    /// - Parameter color: overrides the tone (handy inside a button, where you want the label color).
    public init(tone: CozyTone = .matcha, color: Color? = nil, size: CGFloat = 12) {
        self.tone = tone
        self.color = color
        self.size = size
    }

    public var body: some View {
        let fill = color ?? theme.palette.tone(tone).face
        return HStack(spacing: size * 0.6) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(fill)
                    .frame(width: size, height: size)
                    .offset(y: up && !reduceMotion ? -size * 0.55 : size * 0.15)
                    .animation(
                        reduceMotion ? nil : Animation.easeInOut(duration: 0.45)
                            .repeatForever(autoreverses: true).delay(Double(index) * 0.15),
                        value: up)
            }
        }
        .frame(height: size * 2)
        .onAppear { up = true }
        .accessibilityElement()
        .accessibilityLabel(Text("Loading"))
    }
}

/// A grey placeholder block with a shimmer, for content that is still loading.
public struct CozySkeleton: View {
    @Environment(\.cozyTheme) private var theme

    private let width: CGFloat?
    private let height: CGFloat
    private let cornerRadius: CGFloat

    public init(width: CGFloat? = nil, height: CGFloat = 16, cornerRadius: CGFloat = 8) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(theme.palette.border)
            .frame(width: width, height: height)
            .cozyShimmer()
            .accessibilityHidden(true)
    }
}

// MARK: - Ripple (used behind the current lesson node)

struct CozyRipple: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var go = false

    let color: Color

    var body: some View {
        Circle()
            .strokeBorder(color, lineWidth: 5)
            .scaleEffect(go ? 1.45 : 1)
            .opacity(go ? 0 : 0.7)
            .animation(reduceMotion ? nil : Animation.easeOut(duration: 1.5).repeatForever(autoreverses: false),
                       value: go)
            .onAppear { go = !reduceMotion }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
