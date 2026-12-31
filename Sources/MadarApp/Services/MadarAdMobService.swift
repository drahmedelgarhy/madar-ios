import AppTrackingTransparency
import Foundation
import GoogleMobileAds
import UIKit

enum MadarAdUnitIDs {
    static let appID = "ca-app-pub-6585513721433011~5416671997"
    static let appOpen = "ca-app-pub-6585513721433011/3504824527"
    static let banner = "ca-app-pub-6585513721433011/7851263640"
    static let interstitial = "ca-app-pub-6585513721433011/9878661182"
    static let native = "ca-app-pub-6585513721433011/7116766474"
    static let rewardedInterstitial = "ca-app-pub-6585513721433011/1970794737"
}

@Observable
@MainActor
final class MadarAdMobService: NSObject {
    var isSDKReady: Bool = false
    var isShowingFullScreenAd: Bool = false
    var sessionUnlockedTrackIDs: Set<String> = []
    var lastStatusMessage: String?

    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var appOpenAd: AppOpenAd?
    @ObservationIgnored private var appOpenLoadDate: Date?
    @ObservationIgnored private var lastAppOpenShownDate: Date?

    @ObservationIgnored private var interstitialAd: InterstitialAd?
    @ObservationIgnored private var lastInterstitialShownDate: Date?
    @ObservationIgnored private var navigationInteractionCount: Int = 0

    @ObservationIgnored private var rewardedInterstitialAd: RewardedInterstitialAd?

    func isTrackTemporarilyUnlocked(_ trackID: String) -> Bool {
        sessionUnlockedTrackIDs.contains(trackID)
    }

    func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

        Task { [weak self] in
            // Wait briefly so the main iOS window is active before requesting ATT (Apple 5.1.2 requirement)
            try? await Task.sleep(for: .milliseconds(1200))
            if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                _ = await ATTrackingManager.requestTrackingAuthorization()
            }
            guard let self else { return }
            MobileAds.shared.start { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.isSDKReady = true
                    await self.preloadAllFullScreenUnits()
                }
            }
        }
    }

    private func preloadAllFullScreenUnits() async {
        await loadAppOpenAd()
        await loadInterstitialAd()
        await loadRewardedInterstitialAd()
    }

    // MARK: - 1. App Open Ad (ca-app-pub-6585513721433011/3504824527)
    func loadAppOpenAd() async {
        guard isSDKReady else { return }
        do {
            let ad = try await AppOpenAd.load(with: MadarAdUnitIDs.appOpen, request: Request())
            ad.fullScreenContentDelegate = self
            self.appOpenAd = ad
            self.appOpenLoadDate = Date()
        } catch {
            self.appOpenAd = nil
        }
    }

    func handleAppDidBecomeActive(isPro: Bool, isOnboardingActive: Bool) {
        guard isSDKReady, !isPro, !isOnboardingActive, !isShowingFullScreenAd else { return }

        if let lastShown = lastAppOpenShownDate, Date().timeIntervalSince(lastShown) < 120 {
            return
        }

        if let loadedAt = appOpenLoadDate, Date().timeIntervalSince(loadedAt) > 4 * 3600 {
            appOpenAd = nil
        }

        guard let ad = appOpenAd, let rootVC = Self.topViewController() else {
            Task { await loadAppOpenAd() }
            return
        }

        isShowingFullScreenAd = true
        lastAppOpenShownDate = Date()
        ad.present(from: rootVC)
    }

    // MARK: - 3. Interstitial Ad (ca-app-pub-6585513721433011/9878661182)
    func loadInterstitialAd() async {
        guard isSDKReady else { return }
        do {
            let ad = try await InterstitialAd.load(with: MadarAdUnitIDs.interstitial, request: Request())
            ad.fullScreenContentDelegate = self
            self.interstitialAd = ad
        } catch {
            self.interstitialAd = nil
        }
    }

    func registerNavigationAndMaybeShowInterstitial(isPro: Bool) {
        guard isSDKReady, !isPro, !isShowingFullScreenAd else { return }
        navigationInteractionCount += 1
        // Gentle frequency cap: show after every 5th major tab switch & at least 3 minutes apart
        guard navigationInteractionCount >= 5 else { return }
        if let last = lastInterstitialShownDate, Date().timeIntervalSince(last) < 180 {
            return
        }
        guard let ad = interstitialAd, let rootVC = Self.topViewController() else {
            Task { await loadInterstitialAd() }
            return
        }

        navigationInteractionCount = 0
        isShowingFullScreenAd = true
        lastInterstitialShownDate = Date()
        ad.present(from: rootVC)
    }

    // MARK: - 5. Rewarded Interstitial Ad (ca-app-pub-6585513721433011/1970794737)
    func loadRewardedInterstitialAd() async {
        guard isSDKReady else { return }
        do {
            let ad = try await RewardedInterstitialAd.load(
                with: MadarAdUnitIDs.rewardedInterstitial,
                request: Request()
            )
            ad.fullScreenContentDelegate = self
            self.rewardedInterstitialAd = ad
        } catch {
            self.rewardedInterstitialAd = nil
        }
    }

    func unlockTrackViaRewardedInterstitial(
        trackID: String,
        isPro: Bool,
        onUnlocked: @escaping () -> Void
    ) {
        if isPro || sessionUnlockedTrackIDs.contains(trackID) {
            onUnlocked()
            return
        }

        guard let ad = rewardedInterstitialAd, let rootVC = Self.topViewController() else {
            lastStatusMessage = "جارٍ تجهيز الإعلان القصير… جرّب مرة أخرى بعد لحظة."
            Task { await loadRewardedInterstitialAd() }
            return
        }

        lastStatusMessage = nil
        isShowingFullScreenAd = true
        ad.present(from: rootVC) { [weak self] in
            Task { @MainActor [weak self] in
                self?.sessionUnlockedTrackIDs.insert(trackID)
                self?.lastStatusMessage = "تم فتح الصوت لهذه الجلسة بنجاح ✓"
                onUnlocked()
            }
        }
    }

    static func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let window = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first,
              var top = window.rootViewController else {
            return nil
        }
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}

extension MadarAdMobService: FullScreenContentDelegate {
    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isShowingFullScreenAd = false
            if ad is AppOpenAd {
                self.appOpenAd = nil
                await self.loadAppOpenAd()
            } else if ad is InterstitialAd {
                self.interstitialAd = nil
                await self.loadInterstitialAd()
            } else if ad is RewardedInterstitialAd {
                self.rewardedInterstitialAd = nil
                await self.loadRewardedInterstitialAd()
            }
        }
    }

    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isShowingFullScreenAd = false
            if ad is AppOpenAd {
                self.appOpenAd = nil
                await self.loadAppOpenAd()
            } else if ad is InterstitialAd {
                self.interstitialAd = nil
                await self.loadInterstitialAd()
            } else if ad is RewardedInterstitialAd {
                self.rewardedInterstitialAd = nil
                await self.loadRewardedInterstitialAd()
            }
        }
    }
}
