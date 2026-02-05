import SwiftUI

struct JuzIndexView: View {
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    // Juz names (Arabic)
    private let juzNames = [
        "الم", "سيقول", "تلك الرسل", "لن تنالوا", "والمحصنات",
        "لا يحب الله", "وإذا سمعوا", "ولو أننا", "قال الملأ", "واعلموا",
        "يعتذرون", "وما من دابة", "وما أبرئ", "ربما", "سبحان الذي",
        "قال ألم", "اقترب للناس", "قد أفلح", "وقال الذين", "أمن خلق",
        "اتل ما أوحي", "ومن يقنت", "وما لي", "فمن أظلم", "إليه يرد",
        "حم", "قال فما خطبكم", "قد سمع الله", "تبارك الذي", "عم"
    ]

    var body: some View {
        NavigationView {
            List {
                ForEach(1...30, id: \.self) { juzNumber in
                    JuzRowView(juzNumber: juzNumber, juzName: juzNames[juzNumber - 1])
                        .contentShape(Rectangle())
                        .onTapGesture {
                            quranViewModel.goToJuz(juzNumber)
                            dismiss()
                        }
                }
            }
            .listStyle(.plain)
            .navigationTitle("الأجزاء")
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

struct JuzRowView: View {
    let juzNumber: Int
    let juzName: String
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Juz number
            ZStack {
                Circle()
                    .fill(settingsViewModel.theme.headerColor.opacity(0.15))
                    .frame(width: 45, height: 45)

                Text(ArabicTextHelper.toArabicNumerals(juzNumber))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(settingsViewModel.theme.headerColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("الجزء \(ArabicTextHelper.toArabicNumerals(juzNumber))")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(settingsViewModel.theme.textColor)

                Text(juzName)
                    .font(.system(size: 14))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            }

            Spacer()

            // Page number
            if let startPage = QuranData.shared.getJuzStartPage(juzNumber) {
                Text("صفحة \(ArabicTextHelper.toArabicNumerals(startPage))")
                    .font(.system(size: 12))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
            }
        }
        .padding(.vertical, 8)
    }
}
