import UIKit
import SwiftUI

enum QuranScript: String, CaseIterable, Identifiable {
    case uthmanicHafs = "KFGQPC Uthmanic Script HAFS"
    case indoPak = "IndoPak"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .uthmanicHafs:
            return "Uthmanic Hafs"
        case .indoPak:
            return "IndoPak (Nastaliq)"
        }
    }

    var arabicDisplayName: String {
        switch self {
        case .uthmanicHafs:
            return "حفص"
        case .indoPak:
            return "نستعلیق"
        }
    }

    var fontName: String {
        switch self {
        case .uthmanicHafs:
            return "KFGQPCUthmanicScriptHAFS"
        case .indoPak:
            return "NotoNastaliqUrdu"
        }
    }

    var textResourceName: String {
        switch self {
        case .uthmanicHafs:
            return "quran_text"
        case .indoPak:
            return "quran_text_indopak"
        }
    }
}

class FontManager {
    static let shared = FontManager()

    private init() {
        registerFonts()
    }

    private func registerFonts() {
        // Register custom fonts if not already registered
        let otfFonts = ["KFGQPC Uthmanic Script HAFS Regular"]
        let ttfFonts = ["NotoNastaliqUrdu-Regular"]

        for fontName in otfFonts {
            if let fontURL = Bundle.main.url(forResource: fontName, withExtension: "otf") {
                CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
            }
        }

        for fontName in ttfFonts {
            if let fontURL = Bundle.main.url(forResource: fontName, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
            }
        }
    }

    /// Get UIFont for Quran text
    func quranFont(script: QuranScript, size: CGFloat) -> UIFont {
        if let font = UIFont(name: script.fontName, size: size) {
            return font
        }
        // Fallback to system Arabic font
        return UIFont.systemFont(ofSize: size)
    }

    /// Get SwiftUI Font for Quran text
    func quranSwiftUIFont(script: QuranScript, size: CGFloat) -> Font {
        return Font.custom(script.fontName, size: size)
    }

    /// List all available fonts (for debugging)
    func listAvailableFonts() {
        for family in UIFont.familyNames.sorted() {
            print("Family: \(family)")
            for name in UIFont.fontNames(forFamilyName: family) {
                print("  - \(name)")
            }
        }
    }
}

// Font size presets
enum FontSizePreset: Int, CaseIterable, Identifiable {
    case extraSmall = 0
    case small = 1
    case medium = 2
    case large = 3
    case extraLarge = 4

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .extraSmall: return "Extra Small"
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .extraLarge: return "Extra Large"
        }
    }

    var size: CGFloat {
        switch self {
        case .extraSmall: return 22
        case .small: return 26
        case .medium: return 30
        case .large: return 36
        case .extraLarge: return 42
        }
    }
}
