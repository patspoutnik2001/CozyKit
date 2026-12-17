import SwiftUI
import CozyKit

/// Gallery sections for navigation, lists, bubbles, search, selection controls,
/// achievements and overlays. The dialog, sheet and onboarding are shown by `GalleryView`
/// (they have to sit at the root of the screen), so this view only holds their buttons.
struct BatchOneGallery: View {
    @Binding var showDialog: Bool
    @Binding var showSheet: Bool
    @Binding var showOnboarding: Bool

    @State private var search = ""
    @State private var notifications = true
    @State private var sounds = false
    @State private var agree = true
    @State private var newsletter = false
    @State private var level = "Casual"
    @State private var unlocked = false

    private let fruits = ["Apple", "Banana", "Blueberry", "Cherry", "Grape", "Mango", "Peach", "Pear"]
    private let levelHints = ["Casual": "5 minutes a day", "Regular": "10 minutes a day", "Serious": "20 minutes a day"]

    private var filteredFruits: [String] {
        fruits.filter { search.isEmpty || $0.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 36) {
            Group {
                navigation
                lists
                bubbles
                searchSection
            }
            Group {
                selection
                achievements
                overlays
            }
        }
    }

    // MARK: sections

    private var navigation: some View {
        section("Navigation bar & icon buttons") {
            VStack(spacing: 14) {
                CozyNavigationBar("Lessons", subtitle: "Unit 3", onBack: {}) {
                    CozyStatPill.streak(7)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                CozyNavigationBar("Settings")
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                HStack(spacing: 14) {
                    CozyIconButton(systemImage: "xmark", label: "Close") {}
                    CozyIconButton(systemImage: "heart.fill", label: "Like", tone: .berry) {}
                    CozyIconButton(systemImage: "bell.fill", label: "Notifications", tone: .sunny) {}
                    CozyIconButton(systemImage: "plus", label: "Add", tone: .matcha, size: 48) {}
                }
            }
        }
    }

    private var lists: some View {
        section("List rows") {
            CozyListSection("Settings") {
                CozyListRow("Language", subtitle: "App and lessons", systemImage: "globe",
                            tone: .blueberry, action: {}) {
                    CozyRowValue("English")
                    CozyRowChevron()
                }
                CozyListDivider()
                CozyListRow("Daily reminders", systemImage: "bell.fill", tone: .peach) {
                    Toggle("", isOn: $notifications)
                        .toggleStyle(.cozy)
                        .accessibilityLabel("Daily reminders")
                }
                CozyListDivider()
                CozyListRow("Sound effects", systemImage: "speaker.wave.2.fill", tone: .lavender) {
                    Toggle("", isOn: $sounds)
                        .toggleStyle(.cozy(tone: .lavender))
                        .accessibilityLabel("Sound effects")
                }
                CozyListDivider()
                CozyListRow("Delete account", systemImage: "trash.fill", tone: .berry, action: {})
            }
        }
    }

    private var bubbles: some View {
        section("Speech bubbles") {
            CozyMochiSays("Nice! You finished your first lesson.", mood: .cheer)
            CozyMochiSays("Tip: tap a word to hear it.", mood: .thinking, tone: .lavender)
            HStack(spacing: 28) {
                CozySpeechBubble(edge: .bottom) { Text("Hi!") }
                CozySpeechBubble(edge: .top, tone: .peach) { Text("Hey") }
                CozySpeechBubble(edge: .trailing, tone: .matcha) { Text("Yay") }
            }
        }
    }

    private var searchSection: some View {
        section("Search") {
            CozySearchBar(text: $search, placeholder: "Search fruit")
            if filteredFruits.isEmpty {
                CozyMochiSays("No fruit found. Try another word!", mood: .sad)
            } else {
                CozyListSection {
                    ForEach(filteredFruits, id: \.self) { fruit in
                        CozyListRow(fruit, systemImage: "leaf.fill", tone: .matcha, action: {}) {
                            CozyRowChevron()
                        }
                        if fruit != filteredFruits.last {
                            CozyListDivider()
                        }
                    }
                }
            }
        }
    }

    private var selection: some View {
        section("Checkbox & radio") {
            CozyCheckbox(isOn: $agree, label: "I agree to the terms")
            CozyCheckbox(isOn: $newsletter, label: "Send me tips", tone: .blueberry)
            Text("How much do you want to practice?").font(CozyFont.headline)
            CozyRadioGroup(["Casual", "Regular", "Serious"], selection: $level,
                           title: { $0 }, subtitle: { levelHints[$0] })
        }
    }

    private var achievements: some View {
        section("Streak week & achievements") {
            CozyCard {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("7 day streak").font(CozyFont.title)
                        Spacer()
                        CozyStatPill.streak(7)
                    }
                    CozyStreakWeek(completed: [true, true, false, true, false, false, false], todayIndex: 4)
                }
            }
            HStack(alignment: .top, spacing: 8) {
                CozyAchievementBadge("First lesson", systemImage: "star.fill", isUnlocked: true, size: 72)
                CozyAchievementBadge("Week warrior", subtitle: "7 day streak", systemImage: "flame.fill",
                                     tone: .peach, isUnlocked: unlocked, progress: 0.7, size: 72)
                CozyAchievementBadge("Scholar", systemImage: "book.fill", tone: .blueberry,
                                     isUnlocked: false, progress: 0.3, size: 72)
            }
            CozyButton(unlocked ? "Lock again" : "Unlock Week warrior", systemImage: "sparkles",
                       tone: .peach, variant: .outline, size: .small, fullWidth: false) {
                unlocked.toggle()
            }
        }
    }

    private var overlays: some View {
        section("Dialog, bottom sheet & onboarding") {
            CozyButton("Show dialog", systemImage: "bubble.left.fill", tone: .blueberry) { showDialog = true }
            CozyButton("Show bottom sheet", systemImage: "arrow.up.square.fill", tone: .lavender) { showSheet = true }
            CozyButton("Show onboarding", systemImage: "hand.wave.fill", tone: .peach) { showOnboarding = true }
        }
    }

    // MARK: helper

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(CozyFont.title)
            content()
        }
    }
}
