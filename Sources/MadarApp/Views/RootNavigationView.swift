import SwiftData
import SwiftUI

enum MadarTab: String, CaseIterable, Identifiable {
    case today
    case sky
    case focus
    case journal
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "اليوم"
        case .sky: return "السماء"
        case .focus: return "النوم والتركيز"
        case .journal: return "المفكرة"
        case .more: return "المزيد"
        }
    }

    var iconName: String {
        switch self {
        case .today: return "sun.max.fill"
        case .sky: return "moon.fill"
        case .focus: return "headphones"
        case .journal: return "book.closed.fill"
        case .more: return "square.grid.2x2.fill"
        }
    }
}

struct RootNavigationView: View {
    @Environment(ThemeManager.self) private var themeManager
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
        case .sky:
            SkySpaceHubView()
        case .focus:
            FocusHubView()
        case .journal:
            JournalView()
        case .more:
            MoreHubView()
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

struct MoreHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section = 0

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("القسم", selection: $section) {
                        Text("الشخصية والأكاديمية").tag(0)
                        Text("الإعدادات والاشتراك").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    if section == 0 {
                        PersonalityHubContentView()
                    } else {
                        SettingsContentView()
                    }
                }
            }
            .navigationTitle("المزيد")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
