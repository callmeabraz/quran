import SwiftUI
import Combine

class QuranViewModel: ObservableObject {
    @Published var currentPage: Int = 1 {
        didSet {
            // Save last read page when it changes
            UserDefaults.standard.set(currentPage, forKey: "lastReadPage")
        }
    }

    @Published var selectedVerse: Verse?
    @Published var showVerseActions: Bool = false

    let quranData = QuranData.shared

    /// Navigate to a specific page
    func goToPage(_ page: Int) {
        guard page >= 1 && page <= quranData.totalPages else { return }
        currentPage = page
    }

    /// Navigate to a specific surah (uses current layout's page mapping)
    func goToSurah(_ surahNumber: Int) {
        // Use dynamic page lookup based on current layout
        if let page = quranData.getSurahStartPage(surahNumber) {
            currentPage = page
        }
    }

    /// Clamp current page to valid range for current layout
    func clampCurrentPage() {
        let maxPage = quranData.totalPages
        if currentPage > maxPage {
            currentPage = maxPage
        }
        if currentPage < 1 {
            currentPage = 1
        }
    }

    /// Navigate to a specific juz
    func goToJuz(_ juzNumber: Int) {
        guard let page = quranData.getJuzStartPage(juzNumber) else { return }
        currentPage = page
    }

    /// Get the current page data
    func getCurrentPage() -> QuranPage? {
        quranData.getPage(currentPage)
    }

    /// Select a verse
    func selectVerse(_ verse: Verse?) {
        selectedVerse = verse
        showVerseActions = verse != nil
    }

    /// Deselect current verse
    func deselectVerse() {
        selectedVerse = nil
        showVerseActions = false
    }

    /// Get the surah name for current page
    func getCurrentSurahName() -> String {
        guard let page = getCurrentPage(),
              let surah = quranData.getSurah(page.primarySurah) else {
            return ""
        }
        return surah.nameArabic
    }

    /// Get the juz number for current page
    func getCurrentJuz() -> Int {
        getCurrentPage()?.juz ?? 1
    }

    /// Copy verse text to clipboard
    func copySelectedVerse() {
        guard let verse = selectedVerse else { return }
        UIPasteboard.general.string = verse.text
        deselectVerse()
    }
}
