import SwiftUI

struct ContentView: View {
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    @State private var showSurahIndex = false
    @State private var showJuzIndex = false
    @State private var showPageJump = false
    @State private var showSettings = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main reading view
            QuranPageViewController(currentPage: $quranViewModel.currentPage)
                .ignoresSafeArea(edges: .bottom)

            // Bottom navigation bar
            VStack(spacing: 0) {
                Divider()

                HStack(spacing: 0) {
                    // Surah Index
                    NavButton(icon: "list.bullet", label: "السور") {
                        showSurahIndex = true
                    }

                    // Juz Index
                    NavButton(icon: "books.vertical", label: "الأجزاء") {
                        showJuzIndex = true
                    }

                    // Page Jump
                    NavButton(icon: "arrow.right.arrow.left", label: "صفحة") {
                        showPageJump = true
                    }

                    // Settings
                    NavButton(icon: "gearshape", label: "إعدادات") {
                        showSettings = true
                    }
                }
                .padding(.vertical, 8)
                .background(settingsViewModel.theme.backgroundColor)
            }

            // Verse action bar overlay
            if quranViewModel.showVerseActions {
                VStack {
                    Spacer()
                    VerseActionBar()
                        .padding(.bottom, 70) // Above the nav bar
                }
                .transition(.move(edge: .bottom))
                .animation(.spring(response: 0.3), value: quranViewModel.showVerseActions)
            }
        }
        .background(settingsViewModel.theme.backgroundColor)
        .sheet(isPresented: $showSurahIndex) {
            SurahIndexView()
        }
        .sheet(isPresented: $showJuzIndex) {
            JuzIndexView()
        }
        .sheet(isPresented: $showPageJump) {
            PageJumpView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onAppear {
            // Initialize font manager
            _ = FontManager.shared
        }
    }
}

struct NavButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(label)
                    .font(.system(size: 10))
            }
            .foregroundColor(settingsViewModel.theme.headerColor)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(QuranViewModel())
        .environmentObject(SettingsViewModel())
}
