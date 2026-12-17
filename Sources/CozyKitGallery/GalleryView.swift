import SwiftUI
import CozyKit
import CozyKitTemplates

/// A scrollable showcase of every CozyKit component, like a demo scene in a Unity asset pack.
/// Drop `GalleryView()` into any app to explore, or copy snippets from here.
public struct GalleryView: View {
    @State private var name = ""
    @State private var password = ""
    @State private var notifications = true
    @State private var sounds = false
    @State private var chip = "Food"
    @State private var tab = 0
    @State private var progress = 0.4
    @State private var showToast = false
    @State private var showCelebration = false
    @State private var swatch: CozySwatch = CozySwatches.named("Bubblegum Candy") ?? CozySwatches.all[0]
    @State private var date = Date()
    @State private var dateTime = Date()
    @State private var time = Date()
    @State private var segment = "Day"
    @State private var sliderValue = 0.4
    @State private var servings = 2
    @State private var shake = false
    @State private var popCount = 0
    @State private var burst = false
    @State private var saving = false
    @State private var replay = 0
    @State private var showDialog = false
    @State private var showSheet = false
    @State private var showOnboarding = false
    @State private var plan = "Free"
    @State private var showShowcase = false

    public init() {}

    private let planHints = ["Free": "Lessons with ads", "Plus": "No ads, unlimited hearts", "Family": "Up to 6 people"]

    private let onboardingPages = [
        CozyOnboardingPage(mood: .cheer, title: "Learn by playing",
                           message: "Short, fun lessons that fit into your day.", tone: .peach),
        CozyOnboardingPage(mood: .happy, title: "Keep your streak",
                           message: "Practice a little every day and watch it grow.", tone: .sunny),
        CozyOnboardingPage(mood: .thinking, title: "See your progress",
                           message: "Earn badges and level up as you learn.", tone: .lavender)
    ]

    private let avatarNames = ["AB", "CD", "EF", "GH", "IJ"]
    private let avatarTones: [CozyTone] = [.matcha, .blueberry, .peach, .berry, .sunny]

    private let tabs = [
        CozyTabItem(title: "Learn", systemImage: "house.fill", tone: .matcha),
        CozyTabItem(title: "Quests", systemImage: "shield.fill", tone: .lavender),
        CozyTabItem(title: "Shop", systemImage: "bag.fill", tone: .peach),
        CozyTabItem(title: "Profile", systemImage: "person.fill", tone: .blueberry)
    ]

    private let pathItems = [
        CozyPathItem(id: "1", systemImage: "star.fill", state: .completed),
        CozyPathItem(id: "2", systemImage: "book.fill", state: .current, progress: 0.6),
        CozyPathItem(id: "3", systemImage: "headphones", state: .available, tone: .blueberry),
        CozyPathItem(id: "4", systemImage: "trophy.fill", state: .locked)
    ]

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 36) {
                Group {
                    header
                    showcaseCard
                    colors
                    palette
                    buttons
                    stats
                    progressSection
                }
                Group {
                    inputs
                    pickers
                    dateTimeSection
                    choices
                    cards
                }
                Group {
                    mascot
                    quiz
                    path
                    tabBar
                    moments
                    motion
                }
                BatchOneGallery(showDialog: $showDialog, showSheet: $showSheet,
                                showOnboarding: $showOnboarding)
                BatchTwoGallery()
                ChartsGallery()
            }
            .padding(20)
            .padding(.bottom, 40)
        }
        .cozyScreenBackground()
        .cozyToast(isPresented: $showToast, message: "Saved! Nice work.")
        .cozyDialog(isPresented: $showDialog, mood: .sad, title: "Leave lesson?",
                    message: "You will lose your progress.", confirmTitle: "Keep going",
                    cancelTitle: "Quit") { showToast = true }
        .cozyBottomSheet(isPresented: $showSheet, title: "Pick a plan") {
            CozyRadioGroup(["Free", "Plus", "Family"], selection: $plan,
                           title: { $0 }, subtitle: { planHints[$0] })
            CozyButton("Choose plan") { showSheet = false }
        }
        .fullScreenCover(isPresented: $showShowcase) {
            ZStack(alignment: .topTrailing) {
                CozyTemplatesShowcase()
                CozyIconButton(systemImage: "xmark", label: "Close demo", size: 36) { showShowcase = false }
                    .padding(.trailing, 16)
                    .padding(.top, 6)
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            CozyOnboardingPager(pages: onboardingPages) { showOnboarding = false }
        }
        .fullScreenCover(isPresented: $showCelebration) {
            CozyCelebrationView(
                stats: [
                    CozyRewardStat(systemImage: "bolt.fill", title: "Total XP", value: "+25", tone: .sunny),
                    CozyRewardStat(systemImage: "target", title: "Amazing", value: "92%", tone: .matcha),
                    CozyRewardStat(systemImage: "flame.fill", title: "Streak", value: "7", tone: .peach)
                ]
            ) { showCelebration = false }
        }
    }

    // MARK: sections

    private var header: some View {
        HStack(spacing: 16) {
            MochiView(mood: .happy, size: 96)
            VStack(alignment: .leading, spacing: 4) {
                Text("CozyKit")
                    .font(CozyFont.display)
                Text("A playful, tactile SwiftUI design system.")
                    .font(CozyFont.body)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var showcaseCard: some View {
        CozyCard(tone: .matcha) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Try the full demo app").font(CozyFont.title)
                Text("Welcome, sign up, lessons, shop, leaderboard, stats and profile, all built from ready-made screen templates.")
                    .font(CozyFont.body)
                    .foregroundColor(.secondary)
                CozyButton("Open demo app", systemImage: "play.fill", size: .medium, fullWidth: false) {
                    showShowcase = true
                }
            }
        }
    }

    private var colors: some View {
        section("Colors") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(CozyTone.allCases, id: \.self) { tone in
                    ToneSwatch(tone: tone)
                }
            }
        }
    }


    private var palette: some View {
        section("Pastel palette (\(CozySwatches.all.count) colors)") {
            Text("Every color works as a tone, so buttons, bars, avatars and chips can all use it.")
                .font(CozyFont.body)
                .foregroundColor(.secondary)
            CozyCard(tone: swatch.tone) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(swatch.name).font(CozyFont.headline)
                    HStack(spacing: 14) {
                        CozyAvatar(initials: "PK", tone: swatch.tone, size: 52)
                        CozyChip("Selected", systemImage: "checkmark", tone: swatch.tone)
                        Spacer()
                    }
                    CozyProgressBar(value: 0.65, tone: swatch.tone)
                    CozyButton("Looks good", tone: swatch.tone) {}
                }
            }
            CozySwatchPicker(selection: $swatch)
        }
    }

    private var pickers: some View {
        section("Segmented, slider & stepper") {
            CozySegmentedControl(["Day", "Week", "Month"], selection: $segment) { $0 }
            VStack(alignment: .leading, spacing: 6) {
                Text("Volume \(Int(sliderValue * 100))%").font(CozyFont.caption)
                CozySlider(value: $sliderValue)
            }
            HStack {
                Text("Servings").font(CozyFont.headline)
                Spacer()
                CozyStepper(value: $servings, in: 1...12)
            }
        }
    }

    private var dateTimeSection: some View {
        section("Date & time pickers") {
            CozyDateField("Birthday", selection: $date)
            CozyDateField("Reminder", selection: $dateTime, components: .dateAndTime, tone: .lavender)
            CozyDateField("Wake up", selection: $time, components: .time, tone: .blueberry)
            Text("Inline version").font(CozyFont.caption).foregroundColor(.secondary)
            CozyDateTimePicker(selection: $dateTime)
        }
    }


    private var motion: some View {
        section("Motion") {
            Text("Tap the buttons to see each animation. All of them respect Reduce Motion.")
                .font(CozyFont.body)
                .foregroundColor(.secondary)

            // shake
            CozyCard(tone: .berry) {
                HStack {
                    Label("Wrong answer? Shake!", systemImage: "xmark.circle.fill")
                        .font(CozyFont.headline)
                    Spacer()
                }
            }
            .cozyShake(when: shake)
            CozyButton("Shake", tone: .berry, variant: .outline, size: .small, fullWidth: false) {
                shake = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { shake = false }
            }

            // pop + streak
            HStack(spacing: 20) {
                CozyStatPill.streak(popCount + 7)
                CozyAvatar(initials: "PK", tone: .lavender)
                    .cozyPop(trigger: popCount, amount: 1.25)
                Spacer()
                CozyButton("Pop", tone: .sunny, size: .small, fullWidth: false) { popCount += 1 }
            }

            // sparkles
            HStack {
                ZStack {
                    MochiView(mood: burst ? .cheer : .happy, size: 90)
                    CozySparkleBurst(trigger: burst, radius: 60)
                }
                Spacer()
                CozyButton("Celebrate", tone: .peach, size: .small, fullWidth: false) {
                    burst = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { burst = false }
                }
            }

            // loading button + loader
            CozyButton("Save changes", systemImage: "tray.and.arrow.down.fill", isLoading: saving) {
                saving = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { saving = false }
            }
            HStack(spacing: 28) {
                CozyLoader()
                CozyLoader(tone: .blueberry)
                CozyLoader(tone: .peach, size: 16)
            }

            // skeleton
            CozyCard {
                HStack(spacing: 14) {
                    Circle().fill(Color.gray.opacity(0.25)).frame(width: 52, height: 52).cozyShimmer()
                    VStack(alignment: .leading, spacing: 10) {
                        CozySkeleton(width: 170)
                        CozySkeleton(width: 110, height: 12)
                    }
                    Spacer()
                }
            }

            // staggered entrance
            HStack(spacing: 12) {
                ForEach(0..<5, id: \.self) { index in
                    CozyAvatar(initials: avatarNames[index], tone: avatarTones[index], size: 46)
                        .cozyAppear(delay: Double(index) * 0.1, offsetY: 24, scale: 0.4)
                }
                Spacer()
            }
            .id(replay)
            CozyButton("Replay entrance", tone: .lavender, variant: .outline, size: .small, fullWidth: false) {
                replay += 1
            }
        }
    }

    private var buttons: some View {
        section("Buttons") {
            CozyButton("Continue") {}
            CozyButton("Add friends", systemImage: "person.badge.plus", tone: .blueberry) {}
            CozyButton("Maybe later", tone: .blueberry, variant: .outline) {}
            HStack {
                CozyButton("Small", tone: .peach, size: .small, fullWidth: false) {}
                CozyButton("Medium", tone: .lavender, size: .medium, fullWidth: false) {}
                CozyButton("Delete", tone: .berry, size: .medium, fullWidth: false) {}
            }
            CozyButton("Disabled") {}.disabled(true)
        }
    }

    private var stats: some View {
        section("Stats") {
            HStack(spacing: 20) {
                CozyStatPill.streak(12)
                CozyStatPill.hearts(5)
                CozyStatPill.gems(340)
                CozyStatPill.xp(1280)
            }
        }
    }

    private var progressSection: some View {
        section("Progress") {
            CozyProgressBar(value: progress)
            CozyProgressBar(value: progress, tone: .blueberry, height: 12)
            HStack {
                CozyButton("-10%", tone: .neutral, variant: .outline, size: .small, fullWidth: false) {
                    progress = max(0, progress - 0.1)
                }
                CozyButton("+10%", tone: .matcha, size: .small, fullWidth: false) {
                    progress = min(1, progress + 0.1)
                }
            }
        }
    }

    private var inputs: some View {
        section("Inputs") {
            CozyTextField("Your name", text: $name, systemImage: "person.fill")
            CozyTextField("Password", text: $password, systemImage: "lock.fill", isSecure: true,
                          error: password.isEmpty ? nil : (password.count < 6 ? "At least 6 characters" : nil))
            Toggle("Daily reminders", isOn: $notifications).toggleStyle(.cozy)
            Toggle("Sound effects", isOn: $sounds).toggleStyle(.cozy(tone: .blueberry))
            HStack {
                ForEach(["Food", "Travel", "Work"], id: \.self) { label in
                    CozyChip(label, isSelected: chip == label) { chip = label }
                }
            }
        }
    }

    private var choices: some View {
        section("Choice tiles") {
            CozyChoiceTile("Beginner", subtitle: "I am just starting", leading: "🌱") {}
            CozyChoiceTile("Intermediate", leading: "🌿", state: .selected) {}
            CozyChoiceTile("Correct answer", leading: "🍎", state: .correct) {}
            CozyChoiceTile("Wrong answer", leading: "🧀", state: .wrong) {}
        }
    }

    private var cards: some View {
        section("Cards & avatars") {
            CozyCard {
                HStack(spacing: 14) {
                    CozyAvatar(initials: "PK", tone: .lavender)
                    VStack(alignment: .leading) {
                        Text("Patryk").font(CozyFont.headline)
                        Text("7 day streak").font(CozyFont.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    CozyStatPill.streak(7)
                }
            }
            CozyCard(tone: .sunny) {
                Label("Double XP weekend is on!", systemImage: "sparkles").font(CozyFont.headline)
            }
        }
    }

    private var mascot: some View {
        section("Mascot moods") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(MochiMood.allCases, id: \.self) { mood in
                        VStack {
                            MochiView(mood: mood, size: 110)
                            Text(mood.displayName).font(CozyFont.caption)
                        }
                    }
                }
            }
        }
    }

    private var quiz: some View {
        section("Quiz flow") {
            QuizDemo()
        }
    }

    private var path: some View {
        section("Lesson path") {
            CozyLessonPath(items: pathItems) { _ in }
        }
    }

    private var tabBar: some View {
        section("Tab bar") {
            CozyTabBar(items: tabs, selection: $tab)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var moments: some View {
        section("Feedback moments") {
            CozyButton("Show toast", systemImage: "bell.fill", tone: .peach) { showToast = true }
            CozyButton("Celebrate!", systemImage: "party.popper.fill", tone: .lavender) {
                showCelebration = true
            }
            CozyEmptyState(title: "Nothing here yet",
                           message: "Mochi is taking a nap while you add your first item.",
                           actionTitle: "Add item") {}
        }
    }

    // MARK: helpers

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(CozyFont.title)
            content()
        }
    }
}

private struct ToneSwatch: View {
    @Environment(\.cozyTheme) private var theme
    let tone: CozyTone

    var body: some View {
        let c = theme.palette.tone(tone)
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        Text(tone.displayName)
            .font(CozyFont.caption.weight(.heavy))
            .foregroundColor(c.onFace)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(shape.fill(c.face))
            .background(shape.fill(c.depth).offset(y: 4))
            .padding(.bottom, 4)
    }
}

/// A tiny working quiz: pick an answer, check it, get feedback from Mochi.
private struct QuizDemo: View {
    @State private var selected: Int?
    @State private var checked = false

    private let options = [("The apple", "🍎"), ("The bread", "🍞"), ("The cheese", "🧀")]
    private let correct = 0

    private func state(for index: Int) -> CozyChoiceState {
        if checked {
            if index == correct { return .correct }
            if index == selected { return .wrong }
            return .idle
        }
        return selected == index ? .selected : .idle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CozyProgressBar(value: checked ? 0.6 : 0.4, tone: .matcha, height: 14)
            Text("Which one is “la manzana”?").font(CozyFont.headline)
            ForEach(options.indices, id: \.self) { index in
                CozyChoiceTile(options[index].0, leading: options[index].1, state: state(for: index)) {
                    if !checked { selected = index }
                }
            }
            if checked {
                let isRight = selected == correct
                CozyFeedbackBar(isCorrect: isRight,
                                title: isRight ? "Excellent!" : "Not quite",
                                message: isRight ? nil : "Answer: The apple",
                                buttonTitle: isRight ? "Continue" : "Got it") {
                    withAnimation(CozyMotion.snappy) {
                        checked = false
                        selected = nil
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            } else {
                CozyButton("Check") {
                    withAnimation(CozyMotion.snappy) { checked = true }
                }
                .disabled(selected == nil)
            }
        }
    }
}
