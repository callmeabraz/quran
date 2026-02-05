import SwiftUI

@main
struct QuranApp: App {
    @StateObject private var quranViewModel = QuranViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(quranViewModel)
                .environmentObject(settingsViewModel)
                .onAppear {
                    // Restore last read page
                    quranViewModel.currentPage = settingsViewModel.lastReadPage
                }
        }
    }
}
