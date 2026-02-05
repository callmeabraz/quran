import Foundation

class QuranData: ObservableObject {
    static let shared = QuranData()

    private(set) var verses: [Verse] = []
    private(set) var surahs: [Surah] = []
    private(set) var pageMapping: [Int: PageMapping] = [:]
    private var pageCache: [Int: QuranPage] = [:]

    @Published private(set) var currentScript: QuranScript = .uthmanicHafs
    @Published private(set) var currentLayout: MushafLayout = .madani

    var totalPages: Int { currentLayout.totalPages }
    let totalSurahs = 114
    let totalJuz = 30

    private init() {
        loadData()
    }

    private func loadData() {
        loadVerses()
        loadSurahs()
        loadPageMapping()
    }

    // MARK: - Script and Layout Switching

    /// Switch to a different Quran script (e.g., Uthmanic Hafs, IndoPak)
    func switchScript(_ script: QuranScript) {
        guard script != currentScript else { return }

        currentScript = script

        // Auto-select compatible layout if current layout isn't compatible
        if !currentLayout.compatibleScripts.contains(script) {
            currentLayout = script == .indoPak ? .indoPak16Line : .madani
        }

        reloadData()
    }

    /// Switch to a different mushaf layout (affects page count and mapping)
    func switchLayout(_ layout: MushafLayout) {
        guard layout != currentLayout else { return }

        currentLayout = layout

        // Auto-select compatible script if current script isn't compatible
        if !layout.compatibleScripts.contains(currentScript) {
            currentScript = layout.compatibleScripts.first ?? .uthmanicHafs
        }

        reloadData()
    }

    private func reloadData() {
        loadVerses()
        loadPageMapping()
        clearCache()
    }

    // MARK: - Data Loading

    private func loadVerses() {
        let resourceName = currentLayout.textResource

        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Failed to load \(resourceName).json")
            return
        }

        do {
            verses = try JSONDecoder().decode([Verse].self, from: data)
            print("Loaded \(verses.count) verses from \(resourceName).json")
        } catch {
            print("Failed to decode verses: \(error)")
        }
    }

    private func loadSurahs() {
        guard let url = Bundle.main.url(forResource: "surah_metadata", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Failed to load surah_metadata.json")
            return
        }

        do {
            surahs = try JSONDecoder().decode([Surah].self, from: data)
        } catch {
            print("Failed to decode surahs: \(error)")
        }
    }

    private func loadPageMapping() {
        let resourceName = currentLayout.pageMappingResource

        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Failed to load \(resourceName).json")
            return
        }

        do {
            let stringKeyedMapping = try JSONDecoder().decode([String: PageMapping].self, from: data)
            pageMapping = Dictionary(uniqueKeysWithValues: stringKeyedMapping.compactMap { key, value in
                guard let intKey = Int(key) else { return nil }
                return (intKey, value)
            })
            print("Loaded \(pageMapping.count) page mappings from \(resourceName).json")
        } catch {
            print("Failed to decode page mapping: \(error)")
        }
    }

    // MARK: - Page Access

    /// Get all verses for a specific page
    func getPage(_ pageNumber: Int) -> QuranPage? {
        // Validate page number
        guard pageNumber >= 1 && pageNumber <= totalPages else {
            return nil
        }

        // Check cache first
        if let cached = pageCache[pageNumber] {
            return cached
        }

        guard let mapping = pageMapping[pageNumber] else {
            return nil
        }

        // Filter verses that belong to this page
        let pageVerses = verses.filter { verse in
            // Check if verse is within the page range
            if verse.surah > mapping.start.surah && verse.surah < mapping.end.surah {
                return true
            }
            if verse.surah == mapping.start.surah {
                if mapping.start.surah == mapping.end.surah {
                    return verse.ayah >= mapping.start.ayah && verse.ayah <= mapping.end.ayah
                }
                return verse.ayah >= mapping.start.ayah
            }
            if verse.surah == mapping.end.surah {
                return verse.ayah <= mapping.end.ayah
            }
            return false
        }.sorted { ($0.surah, $0.ayah) < ($1.surah, $1.ayah) }

        let juz = pageVerses.first?.juz ?? 1
        let page = QuranPage(pageNumber: pageNumber, verses: pageVerses, juz: juz)

        // Cache the page
        pageCache[pageNumber] = page

        return page
    }

    /// Get surah by number
    func getSurah(_ number: Int) -> Surah? {
        surahs.first { $0.number == number }
    }

    /// Get juz start page
    func getJuzStartPage(_ juzNumber: Int) -> Int? {
        // Find the first verse of this juz and return its page
        guard let firstVerseOfJuz = verses.first(where: { $0.juz == juzNumber }) else {
            return nil
        }
        return firstVerseOfJuz.page
    }

    /// Get surah start page for current layout
    func getSurahStartPage(_ surahNumber: Int) -> Int? {
        // Find the first verse of this surah and return its page
        guard let firstVerse = verses.first(where: { $0.surah == surahNumber }) else {
            return nil
        }
        return firstVerse.page
    }

    /// Clear page cache (call when font/settings change)
    func clearCache() {
        pageCache.removeAll()
    }

    // MARK: - Layout Helpers

    /// Get available layouts for a given script
    static func availableLayouts(for script: QuranScript) -> [MushafLayout] {
        MushafLayout.allCases.filter { $0.compatibleScripts.contains(script) }
    }

    /// Get default layout for a script
    static func defaultLayout(for script: QuranScript) -> MushafLayout {
        switch script {
        case .uthmanicHafs:
            return .madani
        case .indoPak:
            return .indoPak16Line
        }
    }
}
