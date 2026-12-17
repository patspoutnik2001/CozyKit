import SwiftUI
import CozyKit

/// A tiny complete app built only from the templates:
/// welcome → sign up / log in → tabs (Learn, Stats, Shop, Ranks, Profile),
/// with the lesson and the settings opening full screen.
///
/// Put `CozyTemplatesShowcase()` in a `WindowGroup` to click through everything, then copy the parts you like.
public struct CozyTemplatesShowcase: View {
    private enum Stage {
        case welcome, login, signUp, main
    }

    @State private var stage: Stage = .welcome
    @State private var tab = 0
    @State private var user = CozySampleData.user
    @State private var settings = CozySettingsModel()
    @State private var completedLessons = 2
    @State private var isLoading = false
    @State private var showLesson = false
    @State private var showSettings = false
    @State private var showLevelToast = false

    private let tabs = [
        CozyTabItem(title: "Learn", systemImage: "house.fill", tone: .matcha),
        CozyTabItem(title: "Stats", systemImage: "chart.bar.fill", tone: .blueberry),
        CozyTabItem(title: "Shop", systemImage: "bag.fill", tone: .peach),
        CozyTabItem(title: "Ranks", systemImage: "trophy.fill", tone: .sunny),
        CozyTabItem(title: "Profile", systemImage: "person.fill", tone: .lavender)
    ]

    public init() {}

    public var body: some View {
        ZStack {
            switch stage {
            case .welcome:
                CozyWelcomeScreen(onPrimary: { go(.signUp) }, onSecondary: { go(.login) })
                    .transition(.opacity)
            case .login:
                CozyLoginScreen(isLoading: isLoading,
                                onLogin: { _, _ in fakeNetwork() },
                                onForgotPassword: {},
                                onSocial: { _ in fakeNetwork() },
                                onSwitchToSignUp: { go(.signUp) })
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .signUp:
                CozySignUpScreen(isLoading: isLoading,
                                 onSignUp: { name, _, _ in
                                     user.name = name
                                     fakeNetwork()
                                 },
                                 onSocial: { _ in fakeNetwork() },
                                 onSwitchToLogin: { go(.login) })
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .main:
                mainApp
                    .transition(.opacity)
            }
        }
        .animation(CozyMotion.gentle, value: stage)
        .cozyScreenBackground()
    }

    // MARK: main app

    private var mainApp: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case 0:
                    CozyHomeScreen(user: user, pathItems: CozySampleData.pathItems(completed: completedLessons)) { item in
                        if item.state != .locked { showLesson = true }
                    }
                case 1:
                    CozyStatsScreen()
                case 2:
                    CozyShopScreen(gems: $user.gems)
                case 3:
                    CozyLeaderboardScreen()
                default:
                    CozyProfileScreen(user: user, onSettings: { showSettings = true })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            CozyTabBar(items: tabs, selection: $tab)
        }
        .cozyToast(isPresented: $showLevelToast, message: "Level up!", systemImage: "star.fill", tone: .sunny)
        .fullScreenCover(isPresented: $showLesson) {
            CozyLessonScreen(questions: CozySampleData.questions,
                             hearts: user.hearts,
                             onExit: { showLesson = false },
                             onFinish: { result in finishLesson(result) })
        }
        .fullScreenCover(isPresented: $showSettings) {
            CozySettingsScreen(settings: $settings,
                               onBack: { showSettings = false },
                               onLogout: { showSettings = false; tab = 0; go(.welcome) },
                               onDeleteAccount: { showSettings = false; tab = 0; go(.welcome) })
        }
    }

    // MARK: helpers

    private func go(_ next: Stage) {
        isLoading = false
        withAnimation(CozyMotion.gentle) { stage = next }
    }

    /// Demo only: pretend to call a server, then open the app.
    private func fakeNetwork() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            go(.main)
        }
    }

    private func finishLesson(_ result: CozyLessonResult) {
        showLesson = false
        guard result.completed else { return }
        completedLessons = min(completedLessons + 1, 7)
        user.hearts = max(result.heartsLeft, 1)
        if user.addXP(result.xp) > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { showLevelToast = true }
        }
    }
}
