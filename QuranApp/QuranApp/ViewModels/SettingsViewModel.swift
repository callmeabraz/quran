import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @AppStorage("selectedScript") private var selectedScriptRaw: String = QuranScript.uthmanicHafs.rawValue
    @AppStorage("selectedLayout") private var selectedLayoutRaw: String = MushafLayout.madani.rawValue
    @AppStorage("fontSizePreset") var fontSizePresetRaw: Int = FontSizePreset.medium.rawValue
    @AppStorage("appTheme") var appThemeRaw: String = AppTheme.light.rawValue
    @AppStorage("lastReadPage") var lastReadPage: Int = 1

    var script: QuranScript {
        get { QuranScript(rawValue: selectedScriptRaw) ?? .uthmanicHafs }
        set {
            selectedScriptRaw = newValue.rawValue
            QuranData.shared.switchScript(newValue)
            objectWillChange.send()
        }
    }

    var layout: MushafLayout {
        get { MushafLayout(rawValue: selectedLayoutRaw) ?? .madani }
        set {
            selectedLayoutRaw = newValue.rawValue
            QuranData.shared.switchLayout(newValue)
            objectWillChange.send()
        }
    }

    var fontSizePreset: FontSizePreset {
        get { FontSizePreset(rawValue: fontSizePresetRaw) ?? .medium }
        set {
            fontSizePresetRaw = newValue.rawValue
            QuranData.shared.clearCache()
            objectWillChange.send()
        }
    }

    var theme: AppTheme {
        get { AppTheme(rawValue: appThemeRaw) ?? .light }
        set {
            appThemeRaw = newValue.rawValue
            objectWillChange.send()
        }
    }

    var fontSize: CGFloat {
        fontSizePreset.size
    }

    /// Available layouts for current script
    var availableLayouts: [MushafLayout] {
        QuranData.availableLayouts(for: script)
    }

    /// Current total pages based on layout
    var totalPages: Int {
        layout.totalPages
    }

    func quranFont() -> UIFont {
        FontManager.shared.quranFont(script: script, size: fontSize)
    }

    /// Sync stored preferences with QuranData on app launch
    func syncWithQuranData() {
        if QuranData.shared.currentScript != script {
            QuranData.shared.switchScript(script)
        }
        if QuranData.shared.currentLayout != layout {
            QuranData.shared.switchLayout(layout)
        }
    }

    /// Clamp last read page to valid range when layout changes
    func clampLastReadPage() {
        if lastReadPage > totalPages {
            lastReadPage = totalPages
        }
    }
}
