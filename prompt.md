# Quran App — Claude Code Development Prompt

## Project Overview

Build an iOS Quran reading app using **SwiftUI + UIKit** that replicates the experience of reading a physical mushaf (printed Quran). The app should feel like Apple Books — with page-flipping animations, beautiful Arabic typography, and verse-level interactivity.

**Target**: iOS 17+, iPhone and iPad, Swift, SwiftUI with UIKit where needed (no Expo, no React Native).

---

## Core Requirements

### 1. Page-Flipping Book Interface
- Use `UIPageViewController` wrapped in a SwiftUI `UIViewControllerRepresentable` to create a page-curl animation identical to Apple Books.
- The Quran has **604 pages** in the standard Madani mushaf layout. Each page displays a fixed set of verses.
- Pages turn **right-to-left** (since Arabic reads RTL) — swiping left goes to the next page, swiping right goes back.
- The first page the user sees when opening the app should be **Page 1 (Surah Al-Fatiha)** on the right side.

### 2. Arabic Text Rendering (This is the hardest and most important part)
- Verses must flow as **continuous Arabic paragraph text**, exactly like a printed Quran. Verses are NOT displayed one-per-line. They flow together and wrap naturally at line boundaries, just like English words wrap in a paragraph.
- Use `NSAttributedString` with a custom `UITextView` (non-editable, non-selectable in the default iOS sense) to render the text.
- Each verse ends with an **end-of-ayah marker** ( ۝ ) followed by the verse number in Arabic numerals (e.g., ﴿١﴾, ﴿٢﴾, ﴿١٢٣﴾). Use the proper Unicode decorative ayah markers.
- Text alignment should be **justified** (both right and left edges aligned) with proper Arabic justification (kashida-based stretching if possible, otherwise word-spacing).
- The text must use a proper Quran font. Bundle **KFGQPC Uthmanic Script HAFS** font (or similar Uthmanic font) as the default. This font is freely available. If you cannot bundle it, use the best available system Arabic font and leave a TODO.
- Text direction is **right-to-left**. Ensure the entire layout respects RTL.

### 3. Verse-Level Tap Selection
- When a user taps anywhere on a verse's text, the **entire verse** should highlight with a subtle background color (e.g., light gold/amber with ~20% opacity).
- Only one verse can be selected at a time. Tapping another verse deselects the previous one.
- To achieve this, assign custom `NSAttributedString` attributes to each verse's text range, and use hit-testing on the `UITextView` to determine which verse was tapped.
- When a verse is selected, show a small **action bar** (bottom sheet or floating bar) with options: Copy, Share, Bookmark. This can be a simple SwiftUI overlay for now.

### 4. Page Layout Structure
Each page view should have this visual structure:
```
┌──────────────────────────────────┐
│  Surah Name (centered, top)      │  ← If a new surah starts on this page
│  Decorative header/border        │
├──────────────────────────────────┤
│                                  │
│  بسم الله الرحمن الرحيم          │  ← Bismillah if surah starts here
│                                  │
│  Arabic verse text flows here    │
│  continuously, wrapping at line  │
│  boundaries. Verse 1 ﴿١﴾ then   │
│  verse 2 ﴿٢﴾ continues inline   │
│  and so on across the page...    │
│                                  │
├──────────────────────────────────┤
│  Juz indicator (left)  Page # (center)  Surah name (right)  │
└──────────────────────────────────┘
```

### 5. Navigation
- A **Surah Index** view: List of all 114 surahs with their names (Arabic + transliteration), number of verses, and revelation type (Makki/Madani). Tapping a surah navigates to its starting page.
- A **Juz Index** view: List of all 30 juz with their starting surah/verse. Tapping navigates to the starting page.
- A **page number input** or slider to jump to a specific page (1–604).
- Bottom tab bar or navigation drawer for switching between: Reading view, Surah Index, Juz Index, Settings.

### 6. Settings Page — Arabic Scripts
- A settings screen where the user can select from multiple Arabic script styles. Each "script" is a different font.
- Scripts to support (each as a bundled font file):
  - **Uthmanic Hafs** (default) — the standard Saudi/Madani mushaf style
  - **IndoPak** — the script used in South Asian mushafs
  - **Naskh** — a clean, modern Arabic naskh font
  - **Uthmanic Warsh** — the North African variant
- When the user changes the script, the reading view re-renders with the new font immediately.
- Also include settings for:
  - **Font size**: Slider from small to large (5 levels is fine)
  - **Theme**: Light (cream/white background), Dark (dark background, light text), Sepia
  - **Last read page**: Automatically saved and restored on app launch

---

## Data Model & Structure

### Quran Text Data
- Bundle a JSON file (or SQLite database) containing all Quran text.
- The best source is **Tanzil.net** (tanzil.net/download) — use their "Simple" or "Uthmani" text. If you can't download it, create a structured placeholder with at least the first 3 surahs (Al-Fatiha, Al-Baqarah first 20 verses, Al-Imran first 10 verses) so the UI is testable.
- Data structure per verse:
```json
{
  "surah": 2,
  "ayah": 255,
  "text": "ٱللَّهُ لَآ إِلَـٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ...",
  "page": 42,
  "juz": 3
}
```

### Page Mapping
- Bundle a page mapping that defines which verses appear on each page (1–604) of the standard Madani mushaf.
- Structure:
```json
{
  "1": { "start": {"surah": 1, "ayah": 1}, "end": {"surah": 1, "ayah": 7} },
  "2": { "start": {"surah": 2, "ayah": 1}, "end": {"surah": 2, "ayah": 5} },
  ...
}
```
- If you can't find this mapping data, create it for at least the first 20 pages and leave a clear TODO for the rest.

### Surah Metadata
```json
{
  "number": 2,
  "nameArabic": "البقرة",
  "nameEnglish": "Al-Baqarah",
  "nameTranslation": "The Cow",
  "versesCount": 286,
  "revelationType": "Madani",
  "startPage": 2
}
```

---

## Project Structure

```
QuranApp/
├── QuranApp.swift                    # App entry point
├── Info.plist
├── Assets.xcassets/
│   ├── Colors/                       # Theme colors
│   └── AppIcon/
├── Resources/
│   ├── Fonts/
│   │   ├── KFGQPC-Uthmanic-Script-HAFS.otf
│   │   ├── IndoPak.otf
│   │   ├── Naskh.otf
│   │   └── Warsh.otf
│   ├── quran_text.json               # Full Quran text
│   ├── page_mapping.json             # Verse-to-page mapping
│   └── surah_metadata.json           # Surah info
├── Models/
│   ├── Verse.swift                   # Verse data model
│   ├── Surah.swift                   # Surah metadata model
│   ├── Page.swift                    # Page model (contains array of verses)
│   └── QuranData.swift               # Data loader / manager
├── Views/
│   ├── Reading/
│   │   ├── QuranPageViewController.swift    # UIPageViewController wrapper
│   │   ├── SinglePageView.swift             # One page of the mushaf
│   │   ├── QuranTextView.swift              # Custom UITextView for Arabic text
│   │   ├── VerseActionBar.swift             # Actions on selected verse
│   │   └── PageHeaderFooter.swift           # Surah name, page number, juz
│   ├── Navigation/
│   │   ├── SurahIndexView.swift             # List of 114 surahs
│   │   ├── JuzIndexView.swift               # List of 30 juz
│   │   └── PageJumpView.swift               # Jump to page number
│   ├── Settings/
│   │   ├── SettingsView.swift               # Main settings
│   │   ├── ScriptSelectionView.swift        # Choose Arabic font/script
│   │   └── ThemeSelectionView.swift         # Light/Dark/Sepia
│   └── ContentView.swift                    # Root tab view
├── ViewModels/
│   ├── QuranViewModel.swift                 # Main reading state
│   └── SettingsViewModel.swift              # User preferences
├── Utilities/
│   ├── ArabicTextHelper.swift               # Verse number formatting, bismillah handling
│   └── FontManager.swift                    # Load and switch between fonts
└── Extensions/
    └── Color+Theme.swift                    # Theme color definitions
```

---

## Implementation Notes & Gotchas

### Arabic Text Rendering
- When building the `NSAttributedString` for a page, concatenate all verses for that page into a single attributed string. Between verses, insert the end-of-ayah marker with the verse number.
- Use a custom attribute (e.g., `.verseNumber: Int`) on each verse's text range so you can identify which verse was tapped.
- Set the paragraph style to `.baseWritingDirection = .rightToLeft` and `.alignment = .justified`.
- Set `lineBreakMode` to `.byWordWrapping`.

### UIPageViewController RTL Behavior
- Set `spineLocation` to `.min` and `navigationOrientation` to `.horizontal`.
- For RTL page order: the "next" page (higher page number) should be to the LEFT, and the "previous" page should be to the RIGHT. You'll need to handle this in the data source by reversing the navigation direction or adjusting the page index logic.
- Use `.pageCurl` transition style for the book-like feel.

### Font Registration
- All custom fonts must be listed in `Info.plist` under `UIAppFonts` (or the modern equivalent in the app target's Info tab).
- Load fonts with `UIFont(name:size:)` using the PostScript name of the font.

### Bismillah Handling
- Every surah starts with "بسم الله الرحمن الرحيم" except Surah At-Tawbah (surah 9).
- For Surah Al-Fatiha (surah 1), the Bismillah IS verse 1.
- For all other surahs (except 9), the Bismillah is displayed but is NOT a numbered verse — it appears as a decorative header before verse 1.

### Performance
- Don't load all 604 pages at once. `UIPageViewController` only needs the current page and adjacent pages. Load page data lazily.
- Cache rendered `NSAttributedString` instances for recently viewed pages.

### State Persistence
- Use `@AppStorage` or `UserDefaults` for: last read page, selected script, font size, theme.
- On app launch, restore to the last read page.

---

## Phase 1 Deliverables (Build This First)

Focus on getting the core reading experience working:

1. ✅ Xcode project setup with proper structure
2. ✅ Quran text data bundled (at minimum first 3 surahs, ideally all 114)
3. ✅ Page mapping data bundled (at minimum first 20 pages)
4. ✅ `UIPageViewController` with page-curl animation, turning pages RTL
5. ✅ Arabic text rendering with verses flowing as continuous paragraph text
6. ✅ End-of-ayah markers with verse numbers between verses
7. ✅ Verse tap selection with highlight
8. ✅ Page header (surah name) and footer (page number)
9. ✅ Surah index view with navigation to page
10. ✅ Basic settings: font size slider, theme toggle

**Do NOT build in Phase 1**: Audio playback, bookmarking, search, sharing, translation, transliteration. Keep it focused on the core mushaf reading experience.

---

## How to Verify It's Working

1. Open the app → it should show the first page of the Quran (Al-Fatiha)
2. Swipe left → page curls to page 2 (Al-Baqarah begins)
3. The Arabic text flows like a real Quran page — verses are continuous, not one per line
4. Tap on any verse → that verse highlights
5. Tap on a different verse → previous deselects, new one highlights
6. Go to Surah Index → tap Al-Baqarah → jumps to page 2
7. Go to Settings → change font size → text size updates in reading view
8. Close and reopen the app → it returns to the last page you were on

---

## Important Reminders

- **RTL everywhere**: This is an Arabic-first app. All text, navigation, and page turning should feel natural for Arabic readers.
- **Typography matters**: The Quran text must look beautiful and respectful. Use generous line spacing (1.4–1.6x), proper margins, and a warm background color.
- **Test with real Arabic text**: Don't use placeholder Latin text. Always test with actual Quran verses to catch rendering issues with Arabic shaping, ligatures, and diacritical marks (tashkeel/harakat).
- **The page-curl animation is non-negotiable**: Use `UIPageViewController` with `.pageCurl` — do not substitute with a swipe/slide animation.
