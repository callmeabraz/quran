import Foundation

enum MushafLayout: String, CaseIterable, Identifiable {
    case madani = "Madani"
    case indoPak15Line = "IndoPak 15-line"
    case indoPak16Line = "IndoPak 16-line"

    var id: String { rawValue }

    var totalPages: Int {
        switch self {
        case .madani: return 604
        case .indoPak15Line: return 611
        case .indoPak16Line: return 848
        }
    }

    var pageMappingResource: String {
        switch self {
        case .madani: return "page_mapping"
        case .indoPak15Line: return "page_mapping_indopak_15line"
        case .indoPak16Line: return "page_mapping_indopak_16line"
        }
    }

    var textResource: String {
        switch self {
        case .madani: return "quran_text"
        case .indoPak15Line: return "quran_text_indopak_15line"
        case .indoPak16Line: return "quran_text_indopak"
        }
    }

    var compatibleScripts: [QuranScript] {
        switch self {
        case .madani: return [.uthmanicHafs]
        case .indoPak15Line, .indoPak16Line: return [.indoPak]
        }
    }

    var displayDescription: String {
        switch self {
        case .madani: return "604 pages"
        case .indoPak15Line: return "611 pages"
        case .indoPak16Line: return "848 pages"
        }
    }
}

struct PageMapping: Codable {
    let start: VerseReference
    let end: VerseReference
}

struct VerseReference: Codable {
    let surah: Int
    let ayah: Int
}

struct QuranPage: Identifiable {
    let pageNumber: Int
    let verses: [Verse]
    let juz: Int

    var id: Int { pageNumber }

    /// Returns the primary surah number for this page (first surah that appears)
    var primarySurah: Int {
        verses.first?.surah ?? 1
    }

    /// Returns true if a new surah starts on this page
    func startsNewSurah(surahNumber: Int) -> Bool {
        guard let firstVerse = verses.first(where: { $0.surah == surahNumber }) else {
            return false
        }
        return firstVerse.ayah == 1
    }

    /// Returns all surahs that start on this page
    var surahsStartingOnPage: [Int] {
        var startingSurahs: [Int] = []
        var seenSurahs: Set<Int> = []

        for verse in verses {
            if !seenSurahs.contains(verse.surah) && verse.ayah == 1 {
                startingSurahs.append(verse.surah)
            }
            seenSurahs.insert(verse.surah)
        }
        return startingSurahs
    }
}
