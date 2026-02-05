import Foundation

struct Surah: Codable, Identifiable {
    let number: Int
    let nameArabic: String
    let nameEnglish: String
    let nameTranslation: String
    let versesCount: Int
    let revelationType: RevelationType
    let startPage: Int

    var id: Int { number }

    enum RevelationType: String, Codable {
        case makki = "Makki"
        case madani = "Madani"
    }
}
