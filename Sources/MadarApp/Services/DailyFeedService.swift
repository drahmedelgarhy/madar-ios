import Foundation

struct MadarDailyFeedPayload: Codable {
    let version: Int
    let source: String
    let generatedAtUtc: String
    let activeDateIso: String
    let activeDateArabic: String
    let days: [MadarFeedDay]
}

struct MadarFeedDay: Codable, Identifiable {
    var id: String { dateIso }
    let dateIso: String
    let dateArabic: String
    let guides: [MadarDailyGuideItem]
    let articles: [MadarFeedArticleItem]
}

struct MadarDailyGuideItem: Codable, Identifiable, Equatable {
    var id: String { signSlug }
    let signSlug: String
    let signNameAr: String
    let archetypeLabelAr: String
    let elementAr: String
    let dateRangeAr: String
    let headlineAr: String
    let summaryAr: String
    let workAdviceAr: String
    let relationshipAdviceAr: String
    let financeAdviceAr: String
    let wellnessAdviceAr: String
    let goldenTipAr: String
    let energyScore: Int
    let focusScore: Int
    let calmScore: Int
    let bestMatchSlug: String
    let luckyColor: String
    let actionChecklist: [String]
}

struct MadarFeedArticleSection: Codable, Hashable {
    let heading: String
    let body: String
}

struct MadarFeedArticleItem: Codable, Identifiable, Hashable {
    var id: String { slug }
    let slug: String
    let titleAr: String
    let categoryLabelAr: String
    let dateIso: String
    let dateArabic: String
    let quickAnswerAr: String
    let sections: [MadarFeedArticleSection]
    let actionChecklist: [String]
}

@Observable
@MainActor
final class DailyFeedService {
    private static let feedURL = URL(string: "https://abrag.net/feed/madar-daily.json")!
    private static let cacheFileName = "madar_daily_feed_cache.json"

    var payload: MadarDailyFeedPayload?
    var isRefreshing: Bool = false
    var lastSyncStatus: String = "مزامنة محلية جاهزة"

    init() {
        loadBestAvailableLocal()
        Task {
            await refresh()
        }
    }

    var currentDay: MadarFeedDay? {
        guard let days = payload?.days, !days.isEmpty else { return nil }
        let cairoIso = Self.currentCairoHeadlineDateIso()
        if let exact = days.first(where: { $0.dateIso == cairoIso }) {
            return exact
        }
        return days.first(where: { $0.dateIso == payload?.activeDateIso }) ?? days.first
    }

    func guide(for signSlug: String) -> MadarDailyGuideItem? {
        guard let guides = currentDay?.guides else { return nil }
        return guides.first(where: { $0.signSlug == signSlug }) ?? guides.first
    }

    var todayArticles: [MadarFeedArticleItem] {
        currentDay?.articles ?? []
    }

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        var request = URLRequest(url: Self.feedURL)
        request.timeoutInterval = 12
        request.cachePolicy = .reloadIgnoringLocalCacheData

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                lastSyncStatus = "تم التحميل من الذاكرة المحلية"
                return
            }
            let decoded = try JSONDecoder().decode(MadarDailyFeedPayload.self, from: data)
            self.payload = decoded
            saveCache(data)
            lastSyncStatus = "محدّث تلقائياً"
        } catch {
            if payload == nil {
                loadBestAvailableLocal()
            }
            lastSyncStatus = "يعمل بالنسخة المحفوظة"
        }
    }

    private func loadBestAvailableLocal() {
        if let cacheURL = cacheFileURL(),
           let data = try? Data(contentsOf: cacheURL),
           let decoded = try? JSONDecoder().decode(MadarDailyFeedPayload.self, from: data) {
            self.payload = decoded
            return
        }

        let bundledURL = Bundle.main.url(forResource: "daily_feed_fallback", withExtension: "json", subdirectory: "Data")
            ?? Bundle.main.url(forResource: "daily_feed_fallback", withExtension: "json")
        if let bundledURL,
           let data = try? Data(contentsOf: bundledURL),
           let decoded = try? JSONDecoder().decode(MadarDailyFeedPayload.self, from: data) {
            self.payload = decoded
        }
    }

    private func saveCache(_ data: Data) {
        guard let url = cacheFileURL() else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: .atomic)
    }

    private func cacheFileURL() -> URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(Self.cacheFileName)
    }

    static func currentCairoHeadlineDateIso() -> String {
        let cairo = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = cairo
        let now = Date()
        let hour = cal.component(.hour, from: now)
        let targetDate = hour >= 22 ? (cal.date(byAdding: .day, value: 1, to: now) ?? now) : now
        let f = DateFormatter()
        f.calendar = cal
        f.timeZone = cairo
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: targetDate)
    }
}
