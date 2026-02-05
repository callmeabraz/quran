import SwiftUI
import UIKit

struct SinglePageView: View {
    let pageNumber: Int
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                PageHeader(pageNumber: pageNumber)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                Divider()
                    .background(settingsViewModel.theme.dividerColor)

                // Main content
                QuranPageContentView(
                    pageNumber: pageNumber,
                    onVerseTapped: { surah, ayah in
                        if let page = QuranData.shared.getPage(pageNumber),
                           let verse = page.verses.first(where: { $0.surah == surah && $0.ayah == ayah }) {
                            if quranViewModel.selectedVerse?.id == verse.id {
                                quranViewModel.deselectVerse()
                            } else {
                                quranViewModel.selectVerse(verse)
                            }
                        }
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()
                    .background(settingsViewModel.theme.dividerColor)

                // Footer
                PageFooter(pageNumber: pageNumber)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
            .background(settingsViewModel.theme.backgroundColor)
        }
    }
}

struct PageHeader: View {
    let pageNumber: Int
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack {
            // Juz info on the left
            if let page = QuranData.shared.getPage(pageNumber) {
                Text("الجزء \(ArabicTextHelper.toArabicNumerals(page.juz))")
                    .font(.system(size: 14))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            }

            Spacer()

            // Surah name in center
            if let page = QuranData.shared.getPage(pageNumber),
               let surah = QuranData.shared.getSurah(page.primarySurah) {
                Text(surah.nameArabic)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(settingsViewModel.theme.headerColor)
            }

            Spacer()

            // Page number on the right
            Text(ArabicTextHelper.toArabicNumerals(pageNumber))
                .font(.system(size: 14))
                .foregroundColor(settingsViewModel.theme.secondaryTextColor)
        }
        .padding(.vertical, 8)
    }
}

struct PageFooter: View {
    let pageNumber: Int
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack {
            Spacer()
            Text("\(pageNumber)")
                .font(.system(size: 14))
                .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// UIViewRepresentable wrapper for QuranTextView
struct QuranPageContentView: UIViewRepresentable {
    let pageNumber: Int
    let onVerseTapped: (Int, Int) -> Void

    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @EnvironmentObject var quranViewModel: QuranViewModel

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.backgroundColor = .clear

        let textView = QuranTextView()
        textView.tag = 100
        textView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(textView)

        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            textView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        return scrollView
    }

    func updateUIView(_ scrollView: UIScrollView, context: Context) {
        guard let textView = scrollView.viewWithTag(100) as? QuranTextView else { return }

        let font = settingsViewModel.quranFont()
        let theme = settingsViewModel.theme

        textView.backgroundColor = UIColor(theme.backgroundColor)

        // Set up verse tap handler
        textView.onVerseTapped = onVerseTapped

        // Build attributed string for this page
        if let page = QuranData.shared.getPage(pageNumber) {
            let builder = QuranAttributedStringBuilder(
                font: font,
                textColor: theme.uiTextColor,
                theme: theme
            )
            let attributedString = builder.buildAttributedString(
                for: page,
                surahs: QuranData.shared.surahs
            )
            textView.attributedText = attributedString

            // Handle verse highlighting
            if let selectedVerse = quranViewModel.selectedVerse,
               page.verses.contains(where: { $0.id == selectedVerse.id }) {
                textView.highlightVerse(
                    surah: selectedVerse.surah,
                    ayah: selectedVerse.ayah,
                    color: theme.uiHighlightColor
                )
            } else {
                textView.removeHighlight()
            }
        }
    }
}
