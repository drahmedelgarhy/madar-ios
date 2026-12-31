import GoogleMobileAds
import SwiftUI
import UIKit

// MARK: - 2. Banner Ad Card (ca-app-pub-6585513721433011/7851263640)
struct MadarBannerAdCard: View {
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarAdMobService.self) private var adManager
    @Environment(ThemeManager.self) private var themeManager

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        if !subscriptionManager.isPro && adManager.isSDKReady {
            VStack(spacing: 4) {
                MadarBannerRepresentable(adUnitID: MadarAdUnitIDs.banner)
                    .frame(width: 320, height: 50)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(palette.surface))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
        }
    }
}

private struct MadarBannerRepresentable: UIViewRepresentable {
    let adUnitID: String

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: AdSizeBanner)
        banner.adUnitID = adUnitID
        banner.rootViewController = MadarAdMobService.topViewController()
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = MadarAdMobService.topViewController()
        }
    }
}

// MARK: - 4. Native Advanced Ad Card (ca-app-pub-6585513721433011/7116766474)
@Observable
@MainActor
final class MadarNativeAdLoaderModel: NSObject {
    var nativeAd: NativeAd?
    @ObservationIgnored private var adLoader: AdLoader?
    @ObservationIgnored private var hasRequested = false

    func loadIfNeeded() {
        guard !hasRequested else { return }
        hasRequested = true

        let loader = AdLoader(
            adUnitID: MadarAdUnitIDs.native,
            rootViewController: MadarAdMobService.topViewController(),
            adTypes: [.native],
            options: nil
        )
        loader.delegate = self
        self.adLoader = loader
        loader.load(Request())
    }
}

extension MadarNativeAdLoaderModel: NativeAdLoaderDelegate {
    nonisolated func adLoader(_ adLoader: AdLoader, didReceive nativeAd: NativeAd) {
        Task { @MainActor [weak self] in
            self?.nativeAd = nativeAd
        }
    }

    nonisolated func adLoader(_ adLoader: AdLoader, didFailToReceiveAdWithError error: Error) {
        // Gracefully stay collapsed with zero empty UI box
    }
}

struct MadarNativeAdCard: View {
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarAdMobService.self) private var adManager
    @Environment(ThemeManager.self) private var themeManager

    @State private var loader = MadarNativeAdLoaderModel()

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        Group {
            if !subscriptionManager.isPro && adManager.isSDKReady {
                if let ad = loader.nativeAd {
                    MadarNativeAdRepresentable(nativeAd: ad)
                        .frame(minHeight: 118, maxHeight: 136)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(palette.surface))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                } else {
                    Color.clear
                        .frame(height: 0)
                        .onAppear { loader.loadIfNeeded() }
                }
            }
        }
    }
}

private struct MadarNativeAdRepresentable: UIViewRepresentable {
    let nativeAd: NativeAd

    func makeUIView(context: Context) -> NativeAdView {
        let adView = NativeAdView()
        adView.backgroundColor = .clear
        adView.semanticContentAttribute = .forceRightToLeft

        let badge = UILabel()
        badge.text = "إعلان"
        badge.font = .systemFont(ofSize: 10, weight: .bold)
        badge.textColor = UIColor(red: 0.031, green: 0.184, blue: 0.231, alpha: 1)
        badge.backgroundColor = UIColor(red: 0.87, green: 0.95, blue: 0.96, alpha: 1)
        badge.textAlignment = .center
        badge.layer.cornerRadius = 6
        badge.clipsToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView()
        iconView.contentMode = .scaleAspectFill
        iconView.layer.cornerRadius = 12
        iconView.clipsToBounds = true
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let headline = UILabel()
        headline.font = .systemFont(ofSize: 14, weight: .bold)
        headline.textColor = .label
        headline.numberOfLines = 1
        headline.translatesAutoresizingMaskIntoConstraints = false

        let body = UILabel()
        body.font = .systemFont(ofSize: 12, weight: .regular)
        body.textColor = .secondaryLabel
        body.numberOfLines = 2
        body.translatesAutoresizingMaskIntoConstraints = false

        let cta = UIButton(type: .system)
        cta.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold)
        cta.setTitleColor(.white, for: .normal)
        cta.backgroundColor = UIColor(red: 0.031, green: 0.184, blue: 0.231, alpha: 1)
        cta.layer.cornerRadius = 14
        cta.isUserInteractionEnabled = false
        cta.contentEdgeInsets = UIEdgeInsets(top: 6, left: 14, bottom: 6, right: 14)
        cta.translatesAutoresizingMaskIntoConstraints = false

        adView.addSubview(badge)
        adView.addSubview(iconView)
        adView.addSubview(headline)
        adView.addSubview(body)
        adView.addSubview(cta)

        adView.iconView = iconView
        adView.headlineView = headline
        adView.bodyView = body
        adView.callToActionView = cta

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: adView.leadingAnchor, constant: 4),
            iconView.topAnchor.constraint(equalTo: adView.topAnchor, constant: 6),
            iconView.widthAnchor.constraint(equalToConstant: 46),
            iconView.heightAnchor.constraint(equalToConstant: 46),

            badge.topAnchor.constraint(equalTo: adView.topAnchor, constant: 6),
            badge.trailingAnchor.constraint(equalTo: adView.trailingAnchor, constant: -4),
            badge.widthAnchor.constraint(equalToConstant: 36),
            badge.heightAnchor.constraint(equalToConstant: 18),

            headline.topAnchor.constraint(equalTo: adView.topAnchor, constant: 6),
            headline.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 10),
            headline.trailingAnchor.constraint(equalTo: badge.leadingAnchor, constant: -8),

            body.topAnchor.constraint(equalTo: headline.bottomAnchor, constant: 3),
            body.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 10),
            body.trailingAnchor.constraint(equalTo: adView.trailingAnchor, constant: -4),

            cta.topAnchor.constraint(greaterThanOrEqualTo: body.bottomAnchor, constant: 8),
            cta.bottomAnchor.constraint(equalTo: adView.bottomAnchor, constant: -4),
            cta.trailingAnchor.constraint(equalTo: adView.trailingAnchor, constant: -4),
            cta.heightAnchor.constraint(equalToConstant: 30)
        ])

        populate(adView: adView, with: nativeAd)
        return adView
    }

    func updateUIView(_ uiView: NativeAdView, context: Context) {
        populate(adView: uiView, with: nativeAd)
    }

    private func populate(adView: NativeAdView, with ad: NativeAd) {
        (adView.headlineView as? UILabel)?.text = ad.headline
        (adView.bodyView as? UILabel)?.text = ad.body
        (adView.iconView as? UIImageView)?.image = ad.icon?.image
        adView.iconView?.isHidden = (ad.icon == nil)
        (adView.callToActionView as? UIButton)?.setTitle(ad.callToAction ?? "عرض", for: .normal)
        adView.callToActionView?.isHidden = (ad.callToAction == nil)
        adView.nativeAd = ad
    }
}
