import SwiftUI

struct VerseActionBar: View {
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        if let verse = quranViewModel.selectedVerse {
            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.gray.opacity(0.5))
                    .frame(width: 40, height: 4)
                    .padding(.top, 8)

                // Verse reference
                Text("سورة \(QuranData.shared.getSurah(verse.surah)?.nameArabic ?? "") - آية \(ArabicTextHelper.toArabicNumerals(verse.ayah))")
                    .font(.system(size: 14))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
                    .padding(.top, 12)

                // Action buttons
                HStack(spacing: 32) {
                    ActionButton(
                        icon: "doc.on.doc",
                        label: "Copy",
                        action: {
                            quranViewModel.copySelectedVerse()
                        }
                    )

                    ActionButton(
                        icon: "square.and.arrow.up",
                        label: "Share",
                        action: {
                            shareVerse(verse)
                        }
                    )

                    ActionButton(
                        icon: "bookmark",
                        label: "Bookmark",
                        action: {
                            // TODO: Implement bookmarking in future phase
                            quranViewModel.deselectVerse()
                        }
                    )
                }
                .padding(.vertical, 16)
            }
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(settingsViewModel.theme.backgroundColor)
                    .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: -5)
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    private func shareVerse(_ verse: Verse) {
        let surahName = QuranData.shared.getSurah(verse.surah)?.nameArabic ?? ""
        let text = "\(verse.text)\n\n— سورة \(surahName)، آية \(verse.ayah)"

        let activityVC = UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }

        quranViewModel.deselectVerse()
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(settingsViewModel.theme.headerColor)

                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            }
        }
    }
}
