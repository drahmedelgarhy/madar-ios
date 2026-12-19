import Foundation

struct NasaApodItem: Codable, Equatable {
    let title: String
    let date: String
    let explanation: String
    let url: String?
    let mediaType: String?

    enum CodingKeys: String, CodingKey {
        case title
        case date
        case explanation
        case url
        case mediaType = "media_type"
    }

    static let fallback = NasaApodItem(
        title: "Pillars of Creation — أعمدة الخلق في سديم النسر",
        date: "2026-12-19",
        explanation: "تشكيلات عملاقة من الغاز والغبار بين النجوم التقطها التلسكوب الفضائي على بعد نحو 6,500 سنة ضوئية، وتُعد من أشهر الحاضنات النجمية التي تتشكّل فيها النجوم الجديدة.",
        url: nil,
        mediaType: "image"
    )
}

@Observable
@MainActor
final class NasaApodService {
    private static let cacheKey = "madar.nasa.apod.cache.v1"
    private static let endpoint = URL(string: "https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY")!

    var currentItem: NasaApodItem = .fallback
    var isLoading = false

    init() {
        loadCache()
        Task {
            await refresh()
        }
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        var req = URLRequest(url: Self.endpoint)
        req.timeoutInterval = 10

        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return
            }
            let decoded = try JSONDecoder().decode(NasaApodItem.self, from: data)
            self.currentItem = decoded
            if let encoded = try? JSONEncoder().encode(decoded) {
                UserDefaults.standard.set(encoded, forKey: Self.cacheKey)
            }
        } catch {
            // Keep cached or curated scientific fallback seamlessly
        }
    }

    private func loadCache() {
        guard let data = UserDefaults.standard.data(forKey: Self.cacheKey),
              let decoded = try? JSONDecoder().decode(NasaApodItem.self, from: data) else {
            return
        }
        self.currentItem = decoded
    }
}
