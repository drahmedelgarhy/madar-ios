import Foundation

struct MadarRemoteSectionCard: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let badge: String
    let iconName: String
    let actionType: String // "detail_page" | "sound_mix" | "open_sky" | "open_birth_chart" | "open_articles"
    let paragraphs: [String]?
    let highlights: [String]?
    let soundMixVolumes: [String: Float]?
}

private struct MadarRemoteSectionsEnvelope: Codable {
    let updatedAt: String?
    let sections: [MadarRemoteSectionCard]
}

@Observable
@MainActor
final class RemoteSectionsService {
    private static let feedURLString = "https://drahmedelgarhy.github.io/madar-ios/remote-sections.json"
    private static let cacheKey = "madar.remote.sections.cache.v1"

    var sections: [MadarRemoteSectionCard] = []
    var isRefreshing: Bool = false

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.cacheKey),
           let env = try? JSONDecoder().decode(MadarRemoteSectionsEnvelope.self, from: data) {
            self.sections = env.sections
        }
        Task { await refresh() }
    }

    func refresh() async {
        guard let url = URL(string: Self.feedURLString) else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
            req.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return
            }
            let env = try JSONDecoder().decode(MadarRemoteSectionsEnvelope.self, from: data)
            self.sections = env.sections
            UserDefaults.standard.set(data, forKey: Self.cacheKey)
        } catch {
            // Keep cached sections gracefully
        }
    }
}
