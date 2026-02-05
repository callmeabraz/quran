import SwiftUI

struct PageJumpView: View {
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var pageNumber: Double
    @State private var pageText: String = ""

    init() {
        _pageNumber = State(initialValue: 1)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Spacer()

                // Current page display
                VStack(spacing: 8) {
                    Text("الصفحة")
                        .font(.system(size: 18))
                        .foregroundColor(settingsViewModel.theme.secondaryTextColor)

                    Text(ArabicTextHelper.toArabicNumerals(Int(pageNumber)))
                        .font(.system(size: 72, weight: .bold))
                        .foregroundColor(settingsViewModel.theme.headerColor)

                    // Page info
                    if let page = QuranData.shared.getPage(Int(pageNumber)),
                       let surah = QuranData.shared.getSurah(page.primarySurah) {
                        Text(surah.nameArabic)
                            .font(.system(size: 20))
                            .foregroundColor(settingsViewModel.theme.textColor)
                    }
                }

                // Slider
                VStack(spacing: 8) {
                    Slider(
                        value: $pageNumber,
                        in: 1...Double(QuranData.shared.totalPages),
                        step: 1
                    )
                    .accentColor(settingsViewModel.theme.headerColor)
                    .padding(.horizontal, 32)

                    HStack {
                        Text("١")
                        Spacer()
                        Text(ArabicTextHelper.toArabicNumerals(QuranData.shared.totalPages))
                    }
                    .font(.system(size: 14))
                    .foregroundColor(settingsViewModel.theme.secondaryTextColor)
                    .padding(.horizontal, 32)

                    // Show layout info
                    Text(settingsViewModel.layout.rawValue)
                        .font(.system(size: 12))
                        .foregroundColor(settingsViewModel.theme.secondaryTextColor.opacity(0.7))
                }

                // Go button
                Button(action: {
                    quranViewModel.goToPage(Int(pageNumber))
                    dismiss()
                }) {
                    Text("اذهب إلى الصفحة")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(settingsViewModel.theme.headerColor)
                        )
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .background(settingsViewModel.theme.backgroundColor)
            .navigationTitle("انتقال إلى صفحة")
            .navigationBarTitleDisplayMode(.inline)
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                pageNumber = Double(quranViewModel.currentPage)
            }
        }
    }
}
