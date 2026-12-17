import SwiftUI

/// Page indicator: the current dot stretches into a pill.
public struct CozyPageDots: View {
    @Environment(\.cozyTheme) private var theme

    private let count: Int
    private let current: Int
    private let tone: CozyTone

    public init(count: Int, current: Int, tone: CozyTone = .matcha) {
        self.count = max(count, 0)
        self.current = current
        self.tone = tone
    }

    public var body: some View {
        let colors = theme.palette.tone(tone)

        return HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                let active = index == current
                Capsule()
                    .fill(active ? colors.face : theme.palette.border)
                    .frame(width: active ? 28 : 10, height: 10)
                    .background(
                        Capsule()
                            .fill(active ? colors.depth : Color.clear)
                            .offset(y: 2)
                    )
            }
        }
        .padding(.bottom, 2)
        .animation(CozyMotion.snappy, value: current)
        .accessibilityElement()
        .accessibilityLabel(Text("Page \(current + 1) of \(count)"))
    }
}

/// Content of one onboarding page.
public struct CozyOnboardingPage: Identifiable {
    public let id = UUID()
    public let mood: MochiMood
    public let title: String
    public let message: String
    public let tone: CozyTone

    public init(mood: MochiMood = .happy, title: String, message: String, tone: CozyTone = .matcha) {
        self.mood = mood
        self.title = title
        self.message = message
        self.tone = tone
    }
}

/// Full-screen swipeable intro: Mochi, a title and a message per page, page dots and a big button.
public struct CozyOnboardingPager: View {
    @Environment(\.cozyTheme) private var theme
    @State private var index = 0

    private let pages: [CozyOnboardingPage]
    private let nextTitle: LocalizedStringKey
    private let finishTitle: LocalizedStringKey
    private let skipTitle: LocalizedStringKey
    private let onFinish: () -> Void

    public init(pages: [CozyOnboardingPage],
                nextTitle: LocalizedStringKey = "Continue",
                finishTitle: LocalizedStringKey = "Get started",
                skipTitle: LocalizedStringKey = "Skip",
                onFinish: @escaping () -> Void) {
        self.pages = pages
        self.nextTitle = nextTitle
        self.finishTitle = finishTitle
        self.skipTitle = skipTitle
        self.onFinish = onFinish
    }

    private var isLast: Bool { index >= pages.count - 1 }

    private var currentTone: CozyTone {
        pages.indices.contains(index) ? pages[index].tone : .matcha
    }

    public var body: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            HStack {
                Spacer()
                if !isLast {
                    Button(skipTitle) { onFinish() }
                        .font(CozyFont.buttonSmall)
                        .foregroundColor(p.textSecondary)
                        .buttonStyle(.plain)
                        .transition(.opacity)
                }
            }
            .frame(height: 44)
            .padding(.horizontal, 24)

            TabView(selection: $index) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { position, page in
                    pageView(page).tag(position)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            CozyPageDots(count: pages.count, current: index, tone: currentTone)
                .padding(.vertical, 16)

            CozyButton(isLast ? finishTitle : nextTitle, tone: currentTone) {
                if isLast {
                    onFinish()
                } else {
                    withAnimation(CozyMotion.snappy) { index += 1 }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .animation(CozyMotion.snappy, value: isLast)
        .cozyScreenBackground()
    }

    private func pageView(_ page: CozyOnboardingPage) -> some View {
        VStack(spacing: 18) {
            Spacer(minLength: 0)
            MochiView(mood: page.mood, size: 220, tone: page.tone)
            Text(page.title)
                .font(CozyFont.display)
                .foregroundColor(theme.palette.textPrimary)
                .multilineTextAlignment(.center)
            Text(page.message)
                .font(CozyFont.body)
                .foregroundColor(theme.palette.textSecondary)
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 32)
    }
}
