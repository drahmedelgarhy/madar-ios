import SwiftData
import SwiftUI

@main
struct MadarApp: App {
    @State private var themeManager = ThemeManager()
    @State private var subscriptionManager = SubscriptionManager()
    @State private var lockManager = BiometricLockManager()
    @State private var userProfile = UserProfileStore()
    @State private var sleepMixer = SleepSoundMixerEngine()
    @State private var nasaService = NasaApodService()
    @State private var notificationManager = CelestialNotificationManager()
    @State private var articlesService = MadarArticlesService()
    @State private var remoteSections = RemoteSectionsService()
    @State private var dailyZodiacService = DailyZodiacService()
    @State private var adManager = MadarAdMobService()

    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environment(themeManager)
                .environment(subscriptionManager)
                .environment(lockManager)
                .environment(userProfile)
                .environment(sleepMixer)
                .environment(nasaService)
                .environment(notificationManager)
                .environment(articlesService)
                .environment(remoteSections)
                .environment(dailyZodiacService)
                .environment(adManager)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
        .modelContainer(for: [
            MoodEntry.self,
            DailyPriority.self,
            HabitItem.self,
            JournalEntry.self,
            PersonalityResult.self,
            PollVoteRecord.self,
            SavedSoundMix.self,
            SkyObservationEntry.self
        ])
    }
}
