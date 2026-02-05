import Foundation

struct Verse: Codable, Identifiable, Hashable {
    let surah: Int
    let ayah: Int
    let text: String
    let page: Int
    let juz: Int

    var id: String {
        "\(surah):\(ayah)"
    }

    /// Returns the verse number formatted in Arabic numerals
    var arabicVerseNumber: String {
        ArabicTextHelper.toArabicNumerals(ayah)
    }

    /// Returns the end-of-ayah marker with verse number
    var ayahMarker: String {
        " \u{06DD}\(arabicVerseNumber) "  // ۝ followed by number
    }
}
