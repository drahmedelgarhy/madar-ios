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
        case .today: return "الرئيسية"
        case .sky: return "السماء"
        case .focus: return "النوم"
        case .journal: return "المفكرة"
        case .more: return "المزيد"
        }
    }

    var iconName: String {
        switch self {
        case .today: return "house.fill"
        case .sky: return "safari.fill"
        case .focus: return "music.note"
        case .journal: return "book.closed.fill"
        case .more: return "person.fill"
        }
    }

    var inactiveIconName: String {
        switch self {
        case .today: return "house"
        case .sky: return "safari"
        case .focus: return "music.note"
        case .journal: return "book.closed"
        case .more: return "person"
        }
    }
}

@Observable
@MainActor
final class MadarNavigationRouter {
    var activeTab: MadarTab = .today
    var selectedSidebarTab: MadarTab? = .today
    var skySection: SkySpaceSection = .skyMoon
    var focusSection: FocusSubSection = .sleep
    var moreSection: Int = 0

    func navigate(to tab: MadarTab) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            activeTab = tab
            selectedSidebarTab = tab
        }
        CoreHapticsEngine.shared.playLightTap()
    }

    func openSky(_ section: SkySpaceSection = .skyMoon) {
        skySection = section
        navigate(to: .sky)
    }

    func openFocus(_ section: FocusSubSection = .sleep) {
        focusSection = section
        navigate(to: .focus)
    }

    func openMore(_ section: Int = 0) {
        moreSection = section
        navigate(to: .more)
    }
}

struct RootNavigationView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarAdMobService.self) private var adManager
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [HabitItem]

    @State private var router = MadarNavigationRouter()
    @State private var showOnboarding = false

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                NavigationSplitView {
                    List(MadarTab.allCases, selection: $router.selectedSidebarTab) { tab in
                        Label(tab.title, systemImage: tab.iconName)
                            .tag(tab)
                    }
                    .navigationTitle("مدار")
                } detail: {
                    tabDestination(for: router.selectedSidebarTab ?? .today)
                }
            } else {
                ZStack {
                    palette.backgroundGradient.ignoresSafeArea()
                    tabDestination(for: router.activeTab)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    swissCapsuleTabBar
                }
            }
        }
        .environment(router)
        .onAppear {
            seedDefaultHabitsIfNeeded()
            if !userProfile.hasCompletedOnboarding {
                showOnboarding = true
            } else {
                adManager.startIfNeeded()
            }
        }
        .onChange(of: showOnboarding) { _, isShowing in
            if !isShowing {
                adManager.startIfNeeded()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                adManager.handleAppDidBecomeActive(
                    isPro: subscriptionManager.isPro,
                    isOnboardingActive: showOnboarding
                )
            }
        }
        .onChange(of: router.activeTab) { _, _ in
            adManager.registerNavigationAndMaybeShowInterstitial(isPro: subscriptionManager.isPro)
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingFlowView()
        }
    }

    private var swissCapsuleTabBar: some View {
        HStack(spacing: 6) {
            ForEach(MadarTab.allCases) { tab in
                let isSelected = router.activeTab == tab
                Button {
                    router.navigate(to: tab)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isSelected ? tab.iconName : tab.inactiveIconName)
                            .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                        if isSelected {
                            Text(tab.title)
                                .font(.caption.bold())
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                    }
                    .padding(.horizontal, isSelected ? 15 : 11)
                    .padding(.vertical, 10)
                    .background(
                        Capsule(style: .continuous)
                            .fill(isSelected ? palette.accentGold : Color.clear)
                    )
                    .foregroundStyle(isSelected ? palette.onAccent : palette.textSecondary)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)

                if tab != MadarTab.allCases.last {
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(
            Rectangle()
                .fill(palette.surface.opacity(0.97))
                .shadow(color: palette.cardShadow, radius: 14, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(palette.border)
                .frame(height: 0.75)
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
    @Environment(MadarNavigationRouter.self) private var router

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        @Bindable var bindRouter = router
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("القسم", selection: $bindRouter.moreSection) {
                        Text("مجلة مدار").tag(0)
                        Text("الأكاديمية").tag(1)
                        Text("الإعدادات").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    if bindRouter.moreSection == 0 {
                        MadarArticlesView()
                    } else if bindRouter.moreSection == 1 {
                        PersonalityHubContentView()
                    } else {
                        SettingsContentView()
                    }
                }
            }
            .navigationTitle("المكتبة والمزيد")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
