import SwiftUI
import CozyKit

/// A complete multiple-choice lesson: progress bar, hearts, answer tiles, feedback bar,
/// a quit dialog and a celebration (or "out of hearts") ending.
///
/// Pass your own `questions`; everything else is wired up for you.
public struct CozyLessonScreen: View {
    private enum Phase {
        case playing, completed, outOfHearts
    }

    @Environment(\.cozyTheme) private var theme
    @State private var index = 0
    @State private var selected: Int?
    @State private var isChecked = false
    @State private var hearts: Int
    @State private var correctCount = 0
    @State private var showQuit = false
    @State private var phase: Phase = .playing

    private let questions: [CozyQuizQuestion]
    private let startingHearts: Int
    private let xpPerCorrect: Int
    private let onExit: () -> Void
    private let onFinish: (CozyLessonResult) -> Void

    private let praises = ["Excellent!", "Great job!", "Perfect!", "Nice one!"]

    public init(questions: [CozyQuizQuestion],
                hearts: Int = 5,
                xpPerCorrect: Int = 10,
                onExit: @escaping () -> Void,
                onFinish: @escaping (CozyLessonResult) -> Void) {
        self.questions = questions
        self.startingHearts = hearts
        self.xpPerCorrect = xpPerCorrect
        self.onExit = onExit
        self.onFinish = onFinish
        self._hearts = State(initialValue: hearts)
    }

    private var question: CozyQuizQuestion? {
        questions.indices.contains(index) ? questions[index] : nil
    }

    private var isLast: Bool { index >= questions.count - 1 }

    private var isCorrect: Bool {
        guard let question, let selected else { return false }
        return selected == question.correctIndex
    }

    private var result: CozyLessonResult {
        CozyLessonResult(correct: correctCount, total: questions.count, xp: correctCount * xpPerCorrect,
                         heartsLeft: hearts, completed: phase == .completed)
    }

    public var body: some View {
        Group {
            switch phase {
            case .playing:
                lesson
            case .completed:
                CozyCelebrationView(
                    title: "Lesson complete!",
                    subtitle: "\(correctCount) of \(questions.count) correct",
                    stats: [
                        CozyRewardStat(systemImage: "bolt.fill", title: "Total XP",
                                       value: "+\(correctCount * xpPerCorrect)", tone: .sunny),
                        CozyRewardStat(systemImage: "target", title: "Accuracy",
                                       value: "\(CozyProgression.percent(correctCount, of: questions.count))%",
                                       tone: .matcha),
                        CozyRewardStat(systemImage: "heart.fill", title: "Hearts", value: "\(hearts)",
                                       tone: .berry)
                    ]
                ) { onFinish(result) }
            case .outOfHearts:
                outOfHearts
            }
        }
        .cozyScreenBackground()
    }

    // MARK: playing

    private var lesson: some View {
        let p = theme.palette

        return VStack(spacing: 0) {
            HStack(spacing: 14) {
                CozyIconButton(systemImage: "xmark", label: "Close") { showQuit = true }
                CozyProgressBar(value: Double(index + (isChecked ? 1 : 0)) / Double(max(questions.count, 1)),
                                tone: .matcha, height: 16)
                CozyHeartsView(hearts: hearts, maxHearts: startingHearts, size: 18)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            ScrollView {
                if let question {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(question.prompt)
                            .font(CozyFont.title)
                            .foregroundColor(p.textPrimary)
                        ForEach(Array(question.options.enumerated()), id: \.offset) { optionIndex, option in
                            CozyChoiceTile(option.text, leading: option.emoji,
                                           state: tileState(for: optionIndex, question: question)) {
                                if !isChecked { selected = optionIndex }
                            }
                        }
                    }
                    .padding(20)
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                }
            }

            bottomBar
        }
        .cozyDialog(isPresented: $showQuit, mood: .sad, title: "Leave lesson?",
                    message: "You will lose your progress.", confirmTitle: "Keep going",
                    cancelTitle: "Quit", onConfirm: nil, onCancel: onExit)
    }

    private func tileState(for optionIndex: Int, question: CozyQuizQuestion) -> CozyChoiceState {
        if isChecked {
            if optionIndex == question.correctIndex { return .correct }
            if optionIndex == selected { return .wrong }
            return .idle
        }
        return selected == optionIndex ? .selected : .idle
    }

    @ViewBuilder
    private var bottomBar: some View {
        if isChecked, let question {
            CozyFeedbackBar(
                isCorrect: isCorrect,
                title: isCorrect ? praises[index % praises.count] : "Not quite",
                message: isCorrect ? nil : "Answer: \(question.options[question.correctIndex].text)",
                buttonTitle: isLast ? "Finish" : "Continue"
            ) { advance() }
        } else {
            CozyButton("Check") { check() }
                .disabled(selected == nil)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 12)
        }
    }

    // MARK: actions

    private func check() {
        guard let question, let selected else { return }
        withAnimation(CozyMotion.snappy) { isChecked = true }
        if selected == question.correctIndex {
            correctCount += 1
        } else {
            hearts = max(hearts - 1, 0)
        }
    }

    private func advance() {
        withAnimation(CozyMotion.gentle) {
            if hearts == 0 {
                phase = .outOfHearts
            } else if isLast {
                phase = .completed
            } else {
                index += 1
                selected = nil
                isChecked = false
            }
        }
    }

    private func restart() {
        withAnimation(CozyMotion.gentle) {
            index = 0
            selected = nil
            isChecked = false
            hearts = startingHearts
            correctCount = 0
            phase = .playing
        }
    }

    // MARK: out of hearts

    private var outOfHearts: some View {
        VStack(spacing: 8) {
            Spacer()
            CozyEmptyState(mood: .sad, title: "Out of hearts",
                           message: "Take a short break, or practice to earn hearts back.",
                           actionTitle: "Try again") { restart() }
            Spacer()
            CozyButton("Exit", tone: .neutral, variant: .outline, action: onExit)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
    }
}
