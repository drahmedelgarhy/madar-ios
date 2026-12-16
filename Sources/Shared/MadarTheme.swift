import SwiftUI

public enum MadarThemeMode: String, CaseIterable, Identifiable, Codable {
    case auto
    case royalMidnight
    case daylightSky
    case obsidianGold

    public var id: String { rawValue }

    public var arabicTitle: String {
        switch self {
        case .auto: return "تلقائي حسب وقت اليوم"
        case .royalMidnight: return "الأزرق الملكي الليلي"
        case .daylightSky: return "الأزرق النهاري المشرق"
        case .obsidianGold: return "الأوبسيديان الذهبي"
        }
    }

    public var iconName: String {
        switch self {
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
    public let border: Color
    public let accentGold: Color
    public let accentBlue: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let successGreen: Color

    public var backgroundGradient: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }

    public static let royalMidnight = MadarPalette(
        isLight: false,
        bgTop: Color(red: 0.047, green: 0.125, blue: 0.278),
        bgBottom: Color(red: 0.024, green: 0.067, blue: 0.141),
        surface: Color(red: 0.067, green: 0.157, blue: 0.322).opacity(0.84),
        surfaceElevated: Color(red: 0.094, green: 0.212, blue: 0.420).opacity(0.92),
        border: Color(red: 0.855, green: 0.698, blue: 0.255).opacity(0.28),
        accentGold: Color(red: 0.910, green: 0.769, blue: 0.357),
        accentBlue: Color(red: 0.373, green: 0.659, blue: 0.976),
        textPrimary: Color.white,
        textSecondary: Color(red: 0.737, green: 0.808, blue: 0.910),
        successGreen: Color(red: 0.243, green: 0.816, blue: 0.569)
    )

    public static let daylightSky = MadarPalette(
        isLight: true,
        bgTop: Color(red: 0.925, green: 0.957, blue: 0.996),
        bgBottom: Color(red: 0.863, green: 0.914, blue: 0.980),
        surface: Color.white.opacity(0.92),
        surfaceElevated: Color(red: 0.969, green: 0.984, blue: 1.0),
        border: Color(red: 0.149, green: 0.341, blue: 0.667).opacity(0.16),
        accentGold: Color(red: 0.718, green: 0.525, blue: 0.098),
        accentBlue: Color(red: 0.118, green: 0.369, blue: 0.788),
        textPrimary: Color(red: 0.059, green: 0.118, blue: 0.235),
        textSecondary: Color(red: 0.278, green: 0.357, blue: 0.494),
        successGreen: Color(red: 0.086, green: 0.616, blue: 0.396)
    )

    public static let obsidianGold = MadarPalette(
        isLight: false,
        bgTop: Color(red: 0.075, green: 0.075, blue: 0.086),
        bgBottom: Color(red: 0.024, green: 0.024, blue: 0.031),
        surface: Color(red: 0.110, green: 0.106, blue: 0.125).opacity(0.92),
        surfaceElevated: Color(red: 0.153, green: 0.145, blue: 0.173).opacity(0.96),
        border: Color(red: 0.922, green: 0.761, blue: 0.314).opacity(0.32),
        accentGold: Color(red: 0.945, green: 0.788, blue: 0.361),
        accentBlue: Color(red: 0.635, green: 0.737, blue: 0.929),
        textPrimary: Color(red: 0.980, green: 0.976, blue: 0.965),
        textSecondary: Color(red: 0.765, green: 0.745, blue: 0.710),
        successGreen: Color(red: 0.282, green: 0.824, blue: 0.580)
    )

    public static func resolved(for mode: MadarThemeMode, date: Date = Date()) -> MadarPalette {
        switch mode {
        case .royalMidnight:
            return .royalMidnight
        case .daylightSky:
            return .daylightSky
        case .obsidianGold:
            return .obsidianGold
        case .auto:
            let hour = Calendar.current.component(.hour, from: date)
            return (6..<18).contains(hour) ? .daylightSky : .royalMidnight
        }
    }
}

@Observable
public final class ThemeManager {
    private static let modeKey = "madar.theme.mode.v1"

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
        let saved = UserDefaults.standard.string(forKey: Self.modeKey) ?? MadarThemeMode.royalMidnight.rawValue
        self.mode = MadarThemeMode(rawValue: saved) ?? .royalMidnight
    }
}

public struct MadarCardModifier: ViewModifier {
    let palette: MadarPalette
    var cornerRadius: CGFloat = 20

    public func body(content: Content) -> some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(palette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(palette.border, lineWidth: 1)
            )
    }
}

public extension View {
    func madarCard(_ palette: MadarPalette, cornerRadius: CGFloat = 20) -> some View {
        modifier(MadarCardModifier(palette: palette, cornerRadius: cornerRadius))
    }
}
