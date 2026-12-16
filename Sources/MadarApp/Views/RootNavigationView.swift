import SwiftData
import SwiftUI

enum MadarTab: String, CaseIterable, Identifiable {
    case today
    case focus
    case journal
    case personality
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "اليوم"
        case .focus: return "التركيز"
        case .journal: return "المفكرة"
        case .personality: return "الشخصية"
        case .settings: return "الإعدادات"
        }
    }

    var iconName: String {
        switch self {
        case .today: return "sun.max.fill"
        case .focus: return "scope"
        case .journal: return "book.closed.fill"
        case .personality: return "person.2.fill"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct RootNavigationView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(AmbientAudioEngine.self) private var audioEngine
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [HabitItem]

    @State private var selectedTab: MadarTab? = .today
    @State private var activeTab: MadarTab = .today
    @State private var showOnboarding = false

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                NavigationSplitView {
                    List(MadarTab.allCases, selection: $selectedTab) { tab in
                        Label(tab.title, systemImage: tab.iconName)
                            .tag(tab)
                    }
                    .navigationTitle("مدار")
                } detail: {
                    tabDestination(for: selectedTab ?? .today)
                }
            } else {
                TabView(selection: $activeTab) {
                    ForEach(MadarTab.allCases) { tab in
                        tabDestination(for: tab)
                            .tabItem {
                                Label(tab.title, systemImage: tab.iconName)
                            }
                            .tag(tab)
                    }
                }
                .tint(themeManager.palette.accentGold)
            }
        }
        .onAppear {
            seedDefaultHabitsIfNeeded()
            if !userProfile.hasCompletedOnboarding {
                showOnboarding = true
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingFlowView()
        }
    }

    @ViewBuilder
    private func tabDestination(for tab: MadarTab) -> some View {
        switch tab {
        case .today:
            TodayDashboardView()
        case .focus:
            FocusHubView()
        case .journal:
            JournalView()
        case .personality:
            PersonalityHubView()
        case .settings:
            SettingsView()
        }
    }

    private func seedDefaultHabitsIfNeeded() {
        guard habits.isEmpty else { return }
        for (index, item) in MadarSeedContent.defaultHabits.enumerated() {
            modelContext.insert(
                HabitItem(title: item.0, iconName: item.1, streakCount: 0, sortOrder: index)
            )
        }
    }
}
