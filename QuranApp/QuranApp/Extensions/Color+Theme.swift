import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case light
    case dark
    case sepia

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .sepia: return "Sepia"
        }
    }

    var backgroundColor: Color {
        switch self {
        case .light:
            return Color(red: 1.0, green: 0.99, blue: 0.96)  // Warm white
        case .dark:
            return Color(red: 0.1, green: 0.1, blue: 0.12)
        case .sepia:
            return Color(red: 0.96, green: 0.93, blue: 0.85)  // Cream/sepia
        }
    }

    var textColor: Color {
        switch self {
        case .light:
            return Color(red: 0.1, green: 0.08, blue: 0.05)  // Dark brown
        case .dark:
            return Color(red: 0.95, green: 0.93, blue: 0.88)  // Off-white
        case .sepia:
            return Color(red: 0.25, green: 0.2, blue: 0.12)  // Dark sepia
        }
    }

    var highlightColor: Color {
        switch self {
        case .light, .sepia:
            return Color(red: 1.0, green: 0.85, blue: 0.4).opacity(0.3)  // Gold highlight
        case .dark:
            return Color(red: 0.8, green: 0.65, blue: 0.2).opacity(0.3)  // Darker gold
        }
    }

    var secondaryTextColor: Color {
        switch self {
        case .light:
            return Color(red: 0.4, green: 0.35, blue: 0.3)
        case .dark:
            return Color(red: 0.7, green: 0.65, blue: 0.6)
        case .sepia:
            return Color(red: 0.5, green: 0.45, blue: 0.35)
        }
    }

    var headerColor: Color {
        switch self {
        case .light:
            return Color(red: 0.15, green: 0.4, blue: 0.3)  // Islamic green
        case .dark:
            return Color(red: 0.3, green: 0.7, blue: 0.5)  // Lighter green
        case .sepia:
            return Color(red: 0.4, green: 0.35, blue: 0.2)  // Bronze
        }
    }

    var dividerColor: Color {
        switch self {
        case .light:
            return Color(red: 0.8, green: 0.75, blue: 0.65).opacity(0.5)
        case .dark:
            return Color(red: 0.3, green: 0.28, blue: 0.25).opacity(0.5)
        case .sepia:
            return Color(red: 0.7, green: 0.65, blue: 0.55).opacity(0.5)
        }
    }

    // UIColor versions for UIKit
    var uiBackgroundColor: UIColor {
        UIColor(backgroundColor)
    }

    var uiTextColor: UIColor {
        UIColor(textColor)
    }

    var uiHighlightColor: UIColor {
        UIColor(highlightColor)
    }
}

extension Color {
    static let quranGreen = Color(red: 0.15, green: 0.5, blue: 0.35)
    static let quranGold = Color(red: 0.85, green: 0.7, blue: 0.3)
}
