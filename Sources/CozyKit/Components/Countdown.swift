import SwiftUI

/// Hours : minutes : seconds countdown to a date, in chunky tiles. The seconds tile pulses in the
/// last minute. `onFinish` runs once when the time is up.
public struct CozyCountdown: View {
    @Environment(\.cozyTheme) private var theme

    private let until: Date
    private let tone: CozyTone
    private let onFinish: (() -> Void)?

    public init(until: Date, tone: CozyTone = .berry, onFinish: (() -> Void)? = nil) {
        self.until = until
        self.tone = tone
        self.onFinish = onFinish
    }

    /// Splits a number of seconds into hours, minutes and seconds.
    static func parts(remaining: Int) -> (hours: Int, minutes: Int, seconds: Int) {
        let total = max(remaining, 0)
        return (total / 3600, (total % 3600) / 60, total % 60)
    }

    public var body: some View {
        TimelineView(.periodic(from: Date(), by: 1)) { context in
            let remaining = max(0, Int(until.timeIntervalSince(context.date).rounded(.up)))
            let time = CozyCountdown.parts(remaining: remaining)

            HStack(alignment: .top, spacing: 8) {
                unit(time.hours, label: "HRS")
                separator
                unit(time.minutes, label: "MIN")
                separator
                unit(time.seconds, label: "SEC", isUrgent: remaining > 0 && remaining <= 60)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Time left"))
            .accessibilityValue(Text("\(time.hours) hours, \(time.minutes) minutes, \(time.seconds) seconds"))
        }
        .task(id: until) {
            let wait = until.timeIntervalSinceNow
            if wait > 0 {
                try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
            }
            if !Task.isCancelled {
                onFinish?()
            }
        }
    }

    private var separator: some View {
        Text(":")
            .font(.system(size: 32, weight: .heavy, design: .rounded))
            .foregroundColor(theme.palette.textSecondary)
            .frame(height: 60)
    }

    private func unit(_ value: Int, label: LocalizedStringKey, isUrgent: Bool = false) -> some View {
        let p = theme.palette
        let colors = p.tone(tone)
        let shape = RoundedRectangle(cornerRadius: theme.radius.medium, style: .continuous)

        return VStack(spacing: 8) {
            Text(String(format: "%02d", value))
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundColor(colors.accent)
                .contentTransition(.numericText())
                .animation(CozyMotion.snappy, value: value)
                .frame(width: 70, height: 60)
                .background(shape.fill(colors.soft))
                .overlay(shape.strokeBorder(colors.face, lineWidth: 2))
                .background(shape.fill(colors.depth).offset(y: 4))
                .padding(.bottom, 4)
                .cozyPulse(scale: 1.06, duration: 0.5, isActive: isUrgent)
            Text(label)
                .font(CozyFont.caption.weight(.heavy))
                .foregroundColor(p.textSecondary)
        }
    }
}

/// Round countdown for a time limit (for example 30 seconds per question).
/// You own the clock: pass the seconds left and it changes color as time runs out.
public struct CozyTimerRing: View {
    @Environment(\.cozyTheme) private var theme

    private let seconds: Int
    private let total: Int
    private let size: CGFloat

    public init(seconds: Int, total: Int, size: CGFloat = 72) {
        self.seconds = seconds
        self.total = total
        self.size = size
    }

    private var fraction: Double {
        total > 0 ? min(max(Double(seconds) / Double(total), 0), 1) : 0
    }

    private var tone: CozyTone {
        if fraction <= 0.2 { return .berry }
        if fraction <= 0.5 { return .sunny }
        return .matcha
    }

    public var body: some View {
        let colors = theme.palette.tone(tone)

        return ZStack {
            CozyProgressRing(value: fraction, tone: tone, lineWidth: size * 0.14)
                .frame(width: size, height: size)
            Text("\(seconds)")
                .font(.system(size: size * 0.36, weight: .heavy, design: .rounded))
                .foregroundColor(colors.accent)
                .contentTransition(.numericText())
        }
        .animation(CozyMotion.snappy, value: seconds)
        .cozyPulse(scale: 1.08, duration: 0.5, isActive: seconds > 0 && seconds <= 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Time left"))
        .accessibilityValue(Text("\(seconds) seconds"))
    }
}
