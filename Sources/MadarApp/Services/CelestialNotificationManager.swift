import Foundation
import UserNotifications

@Observable
@MainActor
final class CelestialNotificationManager {
    private static let scheduledEventsKey = "madar.scheduled.events.v1"
    private static let dailyReminderKey = "madar.daily.focus.reminder.v1"

    var scheduledEventIDs: Set<String> = []
    var isDailyFocusReminderEnabled: Bool = false
    var statusMessage: String?

    init() {
        let arr = UserDefaults.standard.stringArray(forKey: Self.scheduledEventsKey) ?? []
        self.scheduledEventIDs = Set(arr)
        self.isDailyFocusReminderEnabled = UserDefaults.standard.bool(forKey: Self.dailyReminderKey)
    }

    func toggleEventAlert(_ event: AstronomicalEvent) async {
        if scheduledEventIDs.contains(event.id) {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [event.id])
            scheduledEventIDs.remove(event.id)
            saveEventIDs()
            statusMessage = "تم إلغاء التنبيه لـ \(event.titleAr)."
            return
        }

        let granted = await requestAuthorization()
        guard granted else {
            statusMessage = "يرجى تفعيل الإشعارات لتطبيق مدار من إعدادات iOS."
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "ظاهرة فلكية الليلة: \(event.titleAr)"
        content.body = event.descriptionAr
        content.sound = .default

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: event.eventDate)
        comps.hour = 18
        comps.minute = 30
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let req = UNNotificationRequest(identifier: event.id, content: content, trigger: trigger)

        try? await UNUserNotificationCenter.current().add(req)
        scheduledEventIDs.insert(event.id)
        saveEventIDs()
        statusMessage = "سيتم تنبيهك يوم \(event.displayDateAr) الساعة 6:30 مساءً."
    }

    func toggleDailyFocusReminder(enabled: Bool) async {
        let identifier = "madar.daily.focus.reminder"
        if !enabled {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
            isDailyFocusReminderEnabled = false
            UserDefaults.standard.set(false, forKey: Self.dailyReminderKey)
            return
        }

        let granted = await requestAuthorization()
        guard granted else {
            isDailyFocusReminderEnabled = false
            statusMessage = "يرجى السماح بالإشعارات من إعدادات الجهاز."
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "صباح الوضوح — مدار"
        content.body = "دقيقة واحدة لتسجيل مزاجك وتحديد أهم 3 أولويات لليوم."
        content.sound = .default

        var comps = DateComponents()
        comps.hour = 9
        comps.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        try? await UNUserNotificationCenter.current().add(req)
        isDailyFocusReminderEnabled = true
        UserDefaults.standard.set(true, forKey: Self.dailyReminderKey)
        statusMessage = "تم تفعيل تذكير التركيز الصباحي يومياً الساعة 9:00 صباحاً."
    }

    private func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    private func saveEventIDs() {
        UserDefaults.standard.set(Array(scheduledEventIDs), forKey: Self.scheduledEventsKey)
    }
}
