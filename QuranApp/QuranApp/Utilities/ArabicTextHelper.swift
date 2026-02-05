import Foundation

struct ArabicTextHelper {
    /// Arabic-Indic numerals (Eastern Arabic)
    private static let arabicNumerals: [Character] = ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]

    /// Convert an integer to Arabic numerals
    static func toArabicNumerals(_ number: Int) -> String {
        String(number).map { char in
            if let digit = Int(String(char)) {
                return String(arabicNumerals[digit])
            }
            return String(char)
        }.joined()
    }

    /// End of ayah marker
    static let ayahEndMarker: String = "\u{06DD}"  // ۝

    /// Create the full ayah marker with number
    static func ayahMarker(for ayahNumber: Int) -> String {
        " \(ayahEndMarker)\(toArabicNumerals(ayahNumber)) "
    }

    /// Bismillah text
    static let bismillah = "بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ"

    /// Check if a surah should have bismillah displayed
    /// Al-Fatiha (1) has bismillah as verse 1
    /// At-Tawbah (9) has no bismillah
    /// All other surahs have bismillah as header (not a verse)
    static func shouldShowBismillahHeader(surah: Int, ayah: Int) -> Bool {
        // Show bismillah header at start of surah (ayah 1) for all surahs except 1 and 9
        return ayah == 1 && surah != 1 && surah != 9
    }

    /// Surah name header decoration
    static func surahHeader(name: String) -> String {
        "﷽\n\(name)"
    }
}
