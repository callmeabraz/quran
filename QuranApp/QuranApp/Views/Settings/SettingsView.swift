import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsViewModel: SettingsViewModel
    @EnvironmentObject var quranViewModel: QuranViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                // Arabic Script Section
                Section {
                    ForEach(QuranScript.allCases) { script in
                        ScriptRowView(
                            script: script,
                            isSelected: settingsViewModel.script == script
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                settingsViewModel.script = script
                                settingsViewModel.clampLastReadPage()
                                quranViewModel.clampCurrentPage()
                            }
                        }
                    }
                } header: {
                    Text("Arabic Script")
                } footer: {
                    Text("Choose between Uthmanic (Middle Eastern) and IndoPak (South Asian) scripts")
                }

                // Layout Section (only show when IndoPak selected)
                if settingsViewModel.script == .indoPak {
                    Section {
                        ForEach(settingsViewModel.availableLayouts) { layout in
                            LayoutRowView(
                                layout: layout,
                                isSelected: settingsViewModel.layout == layout
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation {
                                    settingsViewModel.layout = layout
                                    settingsViewModel.clampLastReadPage()
                                    quranViewModel.clampCurrentPage()
                                }
                            }
                        }
                    } header: {
                        Text("Page Layout")
                    } footer: {
                        Text("16-line layout matches most Pakistani/Indian mushafs. 15-line is a compact alternative.")
                    }
                }

                // Font Size Section
                Section {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("حجم الخط")
                            .font(.headline)

                        // Preview text
                        Text("بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ")
                            .font(Font.custom(
                                settingsViewModel.script.fontName,
                                size: settingsViewModel.fontSize
                            ))
                            .frame(maxWidth: .infinity)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(settingsViewModel.theme.backgroundColor)
                            )

                        // Size picker
                        Picker("Font Size", selection: $settingsViewModel.fontSizePresetRaw) {
                            ForEach(FontSizePreset.allCases) { preset in
                                Text(preset.displayName).tag(preset.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Display")
                }

                // Theme Section
                Section {
                    ForEach(AppTheme.allCases) { theme in
                        ThemeRowView(
                            theme: theme,
                            isSelected: settingsViewModel.theme == theme
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            settingsViewModel.theme = theme
                        }
                    }
                } header: {
                    Text("Theme")
                }

                // About Section
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Quran Text")
                        Spacer()
                        Text("Tanzil.net / Quran.com")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Current Layout")
                        Spacer()
                        Text("\(settingsViewModel.layout.totalPages) pages")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.large)
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ScriptRowView: View {
    let script: QuranScript
    let isSelected: Bool
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Script preview
            RoundedRectangle(cornerRadius: 8)
                .fill(settingsViewModel.theme.backgroundColor)
                .frame(width: 50, height: 40)
                .overlay(
                    Text(script.arabicDisplayName)
                        .font(Font.custom(script.fontName, size: 16))
                        .foregroundColor(settingsViewModel.theme.textColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? settingsViewModel.theme.headerColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(script.displayName)
                    .font(.body)

                Text(script == .indoPak ? "South Asian style" : "Middle Eastern style")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(settingsViewModel.theme.headerColor)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}

struct LayoutRowView: View {
    let layout: MushafLayout
    let isSelected: Bool
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(layout.rawValue)
                    .font(.body)

                Text(layout.displayDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(settingsViewModel.theme.headerColor)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ThemeRowView: View {
    let theme: AppTheme
    let isSelected: Bool
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Theme preview
            RoundedRectangle(cornerRadius: 8)
                .fill(theme.backgroundColor)
                .frame(width: 50, height: 40)
                .overlay(
                    Text("ب")
                        .font(.system(size: 20))
                        .foregroundColor(theme.textColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? settingsViewModel.theme.headerColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                )

            Text(theme.displayName)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(settingsViewModel.theme.headerColor)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}
