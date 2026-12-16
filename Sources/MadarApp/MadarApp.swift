import SwiftData
import SwiftUI

@main
struct MadarApp: App {
    @State private var themeManager = ThemeManager()
    @State private var subscriptionManager = SubscriptionManager()
    @State private var audioEngine = AmbientAudioEngine()
    @State private var lockManager = BiometricLockManager()
    @State private var userProfile = UserProfileStore()
    @State private var encyclopedia = MadarEncyclopediaStore()
    @State private var dailyFeed = DailyFeedService()

    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environment(themeManager)
                .environment(subscriptionManager)
                .environment(audioEngine)
                .environment(lockManager)
                .environment(userProfile)
                .environment(encyclopedia)
                .environment(dailyFeed)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(themeManager.preferredColorScheme)
        }
        .modelContainer(for: [
            MoodEntry.self,
            DailyPriority.self,
            HabitItem.self,
            JournalEntry.self,
            PersonalityResult.self,
            PollVoteRecord.self
        ])
    }
}
