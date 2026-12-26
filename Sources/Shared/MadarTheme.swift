import SwiftUI

public enum MadarThemeMode: String, CaseIterable, Identifiable, Codable {
    case swissNordic
    case auto
    case royalMidnight
    case daylightSky
    case obsidianGold

    public var id: String { rawValue }

    public var arabicTitle: String {
        switch self {
        case .swissNordic: return "السويسري البترولي (الافتراضي v2.0)"
        case .auto: return "تلقائي حسب وقت اليوم"
        case .royalMidnight: return "الأزرق الملكي الليلي"
        case .daylightSky: return "الأزرق النهاري المشرق"
        case .obsidianGold: return "الأوبسيديان الذهبي"
        }
    }

    public var iconName: String {
        switch self {
        case .swissNordic: return "circle.lefthalf.filled"
        case .auto: return "sun.haze.fill"
        case .royalMidnight: return "moon.fill"
        case .daylightSky: return "sun.max.fill"
        case .obsidianGold: return "circle.hexagongrid.fill"
        }
    }
}

public struct MadarPalette: Sendable {
    public let isLight: Bool
    public let bgTop: Color
    public let bgBottom: Color
    public let surface: Color
    public let surfaceElevated: Color
    public let mintSurface: Color
    public let heroTop: Color
    public let heroBottom: Color
    public let border: Color
    public let accentGold: Color
    public let accentBlue: Color
    public let onAccent: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let successGreen: Color
    public let cardShadow: Color

    public var backgroundGradient: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }

    public var heroGradient: LinearGradient {
        LinearGradient(colors: [heroTop, heroBottom], startPoint: .topTrailing, endPoint: .bottomLeading)
    }

    public static let swissNordic = MadarPalette(
        isLight: true,
        bgTop: Color(red: 0.969, green: 0.984, blue: 0.988),
        bgBottom: Color(red: 0.941, green: 0.969, blue: 0.976),
        surface: Color.white,
        surfaceElevated: Color(red: 0.918, green: 0.961, blue: 0.969),
        mintSurface: Color(red: 0.918, green: 0.961, blue: 0.969),
        heroTop: Color(red: 0.031, green: 0.184, blue: 0.231),
        heroBottom: Color(red: 0.075, green: 0.388, blue: 0.459),
        border: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.08),
        accentGold: Color(red: 0.031, green: 0.184, blue: 0.231),
        accentBlue: Color(red: 0.043, green: 0.361, blue: 0.431),
        onAccent: Color.white,
        textPrimary: Color(red: 0.031, green: 0.184, blue: 0.231),
        textSecondary: Color(red: 0.357, green: 0.467, blue: 0.502),
        successGreen: Color(red: 0.063, green: 0.678, blue: 0.478),
        cardShadow: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.06)
    )

    public static let royalMidnight = MadarPalette(
        isLight: false,
        bgTop: Color(red: 0.035, green: 0.114, blue: 0.165),
        bgBottom: Color(red: 0.018, green: 0.055, blue: 0.094),
        surface: Color(red: 0.055, green: 0.153, blue: 0.220).opacity(0.92),
        surfaceElevated: Color(red: 0.082, green: 0.208, blue: 0.286).opacity(0.96),
        mintSurface: Color(red: 0.067, green: 0.184, blue: 0.247).opacity(0.94),
        heroTop: Color(red: 0.024, green: 0.153, blue: 0.200),
        heroBottom: Color(red: 0.067, green: 0.341, blue: 0.412),
        border: Color(red: 0.478, green: 0.847, blue: 0.894).opacity(0.20),
        accentGold: Color(red: 0.494, green: 0.863, blue: 0.898),
        accentBlue: Color(red: 0.373, green: 0.698, blue: 0.949),
        onAccent: Color(red: 0.020, green: 0.114, blue: 0.145),
        textPrimary: Color.white,
        textSecondary: Color(red: 0.722, green: 0.824, blue: 0.859),
        successGreen: Color(red: 0.243, green: 0.816, blue: 0.569),
        cardShadow: Color.clear
    )

    public static let daylightSky = MadarPalette(
        isLight: true,
        bgTop: Color(red: 0.933, green: 0.961, blue: 0.996),
        bgBottom: Color(red: 0.878, green: 0.925, blue: 0.984),
        surface: Color.white,
        surfaceElevated: Color(red: 0.937, green: 0.965, blue: 0.996),
        mintSurface: Color(red: 0.914, green: 0.949, blue: 0.992),
        heroTop: Color(red: 0.055, green: 0.180, blue: 0.388),
        heroBottom: Color(red: 0.118, green: 0.349, blue: 0.675),
        border: Color(red: 0.118, green: 0.310, blue: 0.620).opacity(0.12),
        accentGold: Color(red: 0.075, green: 0.267, blue: 0.569),
        accentBlue: Color(red: 0.118, green: 0.369, blue: 0.788),
        onAccent: Color.white,
        textPrimary: Color(red: 0.059, green: 0.118, blue: 0.235),
        textSecondary: Color(red: 0.278, green: 0.357, blue: 0.494),
        successGreen: Color(red: 0.086, green: 0.616, blue: 0.396),
        cardShadow: Color(red: 0.059, green: 0.118, blue: 0.235).opacity(0.06)
    )

    public static let obsidianGold = MadarPalette(
        isLight: false,
        bgTop: Color(red: 0.075, green: 0.075, blue: 0.086),
        bgBottom: Color(red: 0.024, green: 0.024, blue: 0.031),
        surface: Color(red: 0.110, green: 0.106, blue: 0.125).opacity(0.95),
        surfaceElevated: Color(red: 0.153, green: 0.145, blue: 0.173).opacity(0.98),
        mintSurface: Color(red: 0.137, green: 0.133, blue: 0.157).opacity(0.96),
        heroTop: Color(red: 0.114, green: 0.106, blue: 0.133),
        heroBottom: Color(red: 0.220, green: 0.188, blue: 0.118),
        border: Color(red: 0.922, green: 0.761, blue: 0.314).opacity(0.26),
        accentGold: Color(red: 0.945, green: 0.788, blue: 0.361),
        accentBlue: Color(red: 0.635, green: 0.737, blue: 0.929),
        onAccent: Color.black,
        textPrimary: Color(red: 0.980, green: 0.976, blue: 0.965),
        textSecondary: Color(red: 0.765, green: 0.745, blue: 0.710),
        successGreen: Color(red: 0.282, green: 0.824, blue: 0.580),
        cardShadow: Color.clear
    )

    public static func resolved(for mode: MadarThemeMode, date: Date = Date()) -> MadarPalette {
        switch mode {
        case .swissNordic:
            return .swissNordic
        case .royalMidnight:
            return .royalMidnight
        case .daylightSky:
            return .daylightSky
        case .obsidianGold:
            return .obsidianGold
        case .auto:
            let hour = Calendar.current.component(.hour, from: date)
            return (6..<19).contains(hour) ? .swissNordic : .royalMidnight
        }
    }
}

@Observable
public final class ThemeManager {
    private static let modeKey = "madar.theme.mode.v2"

    public var mode: MadarThemeMode {
        didSet {
            UserDefaults.standard.set(mode.rawValue, forKey: Self.modeKey)
        }
    }

    public var palette: MadarPalette {
        MadarPalette.resolved(for: mode)
    }

    public var preferredColorScheme: ColorScheme? {
        palette.isLight ? .light : .dark
    }

    public init() {
        let saved = UserDefaults.standard.string(forKey: Self.modeKey) ?? MadarThemeMode.swissNordic.rawValue
        self.mode = MadarThemeMode(rawValue: saved) ?? .swissNordic
    }
}

public struct MadarCardModifier: ViewModifier {
    let palette: MadarPalette
    var cornerRadius: CGFloat = 24

    public func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(palette.surface)
                    .shadow(color: palette.cardShadow, radius: 14, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(palette.border, lineWidth: 1)
            )
    }
}

public struct MadarCircularArrowBadge: View {
    public var background: Color = .white
    public var foreground: Color = Color(red: 0.031, green: 0.184, blue: 0.231)
    public var size: CGFloat = 34
    public var symbol: String = "arrow.left"

    public init(
        background: Color = .white,
        foreground: Color = Color(red: 0.031, green: 0.184, blue: 0.231),
        size: CGFloat = 34,
        symbol: String = "arrow.left"
    ) {
        self.background = background
        self.foreground = foreground
        self.size = size
        self.symbol = symbol
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            Image(systemName: symbol)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(foreground)
        }
    }
}

public extension View {
    func madarCard(_ palette: MadarPalette, cornerRadius: CGFloat = 24) -> some View {
        modifier(MadarCardModifier(palette: palette, cornerRadius: cornerRadius))
    }
}
