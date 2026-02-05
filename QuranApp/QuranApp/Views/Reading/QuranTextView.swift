import UIKit
import SwiftUI

/// Custom attribute key for verse identification
extension NSAttributedString.Key {
    static let verseNumber = NSAttributedString.Key("verseNumber")
    static let surahNumber = NSAttributedString.Key("surahNumber")
}

/// UITextView subclass for rendering Quran text with verse tap detection
class QuranTextView: UITextView {
    var onVerseTapped: ((Int, Int) -> Void)?  // (surah, ayah)
    private var highlightedRange: NSRange?

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        isEditable = false
        isSelectable = false
        isScrollEnabled = false
        textContainerInset = UIEdgeInsets(top: 16, left: 20, bottom: 16, right: 20)
        backgroundColor = .clear

        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tapGesture)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self)

        // Adjust for text container inset
        let adjustedLocation = CGPoint(
            x: location.x - textContainerInset.left,
            y: location.y - textContainerInset.top
        )

        // Get character index at tap location
        let characterIndex = layoutManager.characterIndex(
            for: adjustedLocation,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )

        guard characterIndex < textStorage.length else { return }

        // Get verse info from attributes
        let attributes = textStorage.attributes(at: characterIndex, effectiveRange: nil)

        if let surah = attributes[.surahNumber] as? Int,
           let ayah = attributes[.verseNumber] as? Int {
            onVerseTapped?(surah, ayah)
        }
    }

    /// Highlight a specific verse
    func highlightVerse(surah: Int, ayah: Int, color: UIColor) {
        // First, remove any existing highlight
        removeHighlight()

        // Find the range of the verse
        textStorage.enumerateAttributes(in: NSRange(location: 0, length: textStorage.length)) { attributes, range, stop in
            if let verseSurah = attributes[.surahNumber] as? Int,
               let verseAyah = attributes[.verseNumber] as? Int,
               verseSurah == surah && verseAyah == ayah {
                textStorage.addAttribute(.backgroundColor, value: color, range: range)
                highlightedRange = range
                stop.pointee = true
            }
        }
    }

    /// Remove verse highlight
    func removeHighlight() {
        if let range = highlightedRange {
            textStorage.removeAttribute(.backgroundColor, range: range)
            highlightedRange = nil
        }
    }
}

/// Builder for creating attributed strings for Quran pages
class QuranAttributedStringBuilder {
    private let font: UIFont
    private let textColor: UIColor
    private let theme: AppTheme

    init(font: UIFont, textColor: UIColor, theme: AppTheme) {
        self.font = font
        self.textColor = textColor
        self.theme = theme
    }

    func buildAttributedString(for page: QuranPage, surahs: [Surah]) -> NSAttributedString {
        let result = NSMutableAttributedString()

        // Paragraph style for RTL justified text
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .justified
        paragraphStyle.baseWritingDirection = .rightToLeft
        paragraphStyle.lineBreakMode = .byWordWrapping
        paragraphStyle.lineSpacing = font.pointSize * 0.5  // 1.5x line height
        paragraphStyle.paragraphSpacing = font.pointSize * 0.3

        var currentSurah = 0

        for verse in page.verses {
            // Check if new surah starts
            if verse.surah != currentSurah && verse.ayah == 1 {
                currentSurah = verse.surah

                // Add surah header if not Al-Fatiha on page 1
                if let surah = surahs.first(where: { $0.number == verse.surah }) {
                    // Add some spacing before new surah
                    if result.length > 0 {
                        result.append(NSAttributedString(string: "\n\n"))
                    }

                    // Add surah name header
                    let headerStyle = NSMutableParagraphStyle()
                    headerStyle.alignment = .center
                    headerStyle.baseWritingDirection = .rightToLeft

                    let headerAttributes: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: font.pointSize * 0.8, weight: .semibold),
                        .foregroundColor: UIColor(theme.headerColor),
                        .paragraphStyle: headerStyle
                    ]

                    let headerText = "سُورَةُ \(surah.nameArabic)\n"
                    result.append(NSAttributedString(string: headerText, attributes: headerAttributes))

                    // Add bismillah header for surahs other than Al-Fatiha and At-Tawbah
                    if ArabicTextHelper.shouldShowBismillahHeader(surah: verse.surah, ayah: verse.ayah) {
                        let bismillahStyle = NSMutableParagraphStyle()
                        bismillahStyle.alignment = .center
                        bismillahStyle.baseWritingDirection = .rightToLeft
                        bismillahStyle.paragraphSpacing = font.pointSize * 0.5

                        let bismillahAttributes: [NSAttributedString.Key: Any] = [
                            .font: font,
                            .foregroundColor: textColor,
                            .paragraphStyle: bismillahStyle
                        ]

                        result.append(NSAttributedString(string: ArabicTextHelper.bismillah + "\n\n", attributes: bismillahAttributes))
                    }
                }
            }

            // Base attributes for verse text
            let verseAttributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: textColor,
                .paragraphStyle: paragraphStyle,
                .verseNumber: verse.ayah,
                .surahNumber: verse.surah
            ]

            // Add verse text
            result.append(NSAttributedString(string: verse.text, attributes: verseAttributes))

            // Add ayah end marker with number
            let markerAttributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor(theme.headerColor),
                .paragraphStyle: paragraphStyle,
                .verseNumber: verse.ayah,
                .surahNumber: verse.surah
            ]

            let marker = ArabicTextHelper.ayahMarker(for: verse.ayah)
            result.append(NSAttributedString(string: marker, attributes: markerAttributes))
        }

        return result
    }
}
