import SwiftUI

struct SurahIndexView: View {
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(QuranData.shared.surahs) { surah in
                    SurahRowView(surah: surah)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            quranViewModel.goToSurah(surah.number)
                            dismiss()
                        }
                }
            }
            .listStyle(.plain)
            .navigationTitle("السور")
            .navigationBarTitleDisplayMode(.large)
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SurahRowView: View {
    let surah: Surah
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Surah number in decorative frame
            ZStack {
                Image(systemName: "diamond.fill")
                    .font(.system(size: 40))
                    .foregroundColor(settingsViewModel.theme.headerColor.opacity(0.2))

                Text(ArabicTextHelper.toArabicNumerals(surah.number))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(settingsViewModel.theme.headerColor)
            }
            .frame(width: 45, height: 45)

            VStack(alignment: .leading, spacing: 4) {
                // Arabic name
                Text(surah.nameArabic)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(settingsViewModel.theme.textColor)

                // English name and translation
                Text("\(surah.nameEnglish) - \(surah.nameTranslation)")
                    .font(.system(size: 14))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                // Page number (dynamic based on current layout)
                if let page = QuranData.shared.getSurahStartPage(surah.number) {
                    Text("ص \(ArabicTextHelper.toArabicNumerals(page))")
                        .font(.system(size: 12))
                        .foregroundColor(settingsViewModel.theme.secondaryTextColor)
                }

                // Verses count and revelation type
                HStack(spacing: 8) {
                    Text("\(surah.versesCount) آيات")
                        .font(.system(size: 11))
                        .foregroundColor(settingsViewModel.theme.secondaryTextColor)

                    Text(surah.revelationType == .makki ? "مكية" : "مدنية")
                        .font(.system(size: 11))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(surah.revelationType == .makki ?
                                      Color.orange.opacity(0.2) : Color.green.opacity(0.2))
                        )
                        .foregroundColor(surah.revelationType == .makki ?
                                         Color.orange : Color.green)
                }
            }
        }
        .padding(.vertical, 8)
    }
}
