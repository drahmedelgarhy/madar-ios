import SwiftData
import SwiftUI

@main
struct MadarApp: App {
    @State private var themeManager = ThemeManager()
    @State private var subscriptionManager = SubscriptionManager()
    @State private var audioEngine = AmbientAudioEngine()
    @State private var lockManager = BiometricLockManager()

    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environment(themeManager)
                .environment(subscriptionManager)
                .environment(audioEngine)
                .environment(lockManager)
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
