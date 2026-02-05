#!/usr/bin/env python3
"""
Fetch IndoPak Quran text from Quran.com API and create JSON data files.
Also fetches page mapping data for IndoPak layouts.
"""

import json
import urllib.request
import time
import ssl

# Create SSL context that doesn't verify certificates (for simpler fetching)
ssl_context = ssl.create_default_context()
ssl_context.check_hostname = False
ssl_context.verify_mode = ssl.CERT_NONE

BASE_URL = "https://api.quran.com/api/v4"

def fetch_json(url):
    """Fetch JSON from URL with retry logic."""
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'QuranApp/1.0'})
            with urllib.request.urlopen(req, context=ssl_context, timeout=30) as response:
                return json.loads(response.read().decode('utf-8'))
        except Exception as e:
            print(f"  Attempt {attempt + 1} failed: {e}")
            if attempt < 2:
                time.sleep(2)
    return None

def fetch_indopak_text():
    """Fetch IndoPak script text for all 114 surahs."""
    print("Fetching IndoPak text from Quran.com API...")

    all_verses = []

    for surah_num in range(1, 115):
        print(f"  Fetching Surah {surah_num}...")
        url = f"{BASE_URL}/quran/verses/indopak?chapter_number={surah_num}"
        data = fetch_json(url)

        if not data or 'verses' not in data:
            print(f"  ERROR: Failed to fetch Surah {surah_num}")
            continue

        for verse in data['verses']:
            # Parse verse_key (e.g., "1:1" -> surah=1, ayah=1)
            parts = verse['verse_key'].split(':')
            surah = int(parts[0])
            ayah = int(parts[1])

            all_verses.append({
                'surah': surah,
                'ayah': ayah,
                'text': verse['text_indopak']
            })

        # Small delay to be nice to the API
        time.sleep(0.2)

    print(f"Fetched {len(all_verses)} verses")
    return all_verses

def fetch_verse_metadata():
    """Fetch page, juz, hizb metadata for all verses."""
    print("Fetching verse metadata...")

    metadata = {}

    # Fetch by page to get all metadata
    for page_num in range(1, 605):  # Standard 604 pages
        if page_num % 50 == 0:
            print(f"  Fetching page {page_num}...")

        url = f"{BASE_URL}/verses/by_page/{page_num}?words=false&per_page=50"
        data = fetch_json(url)

        if not data or 'verses' not in data:
            continue

        for verse in data['verses']:
            key = verse['verse_key']
            metadata[key] = {
                'page': verse.get('page_number', page_num),
                'juz': verse.get('juz_number', 1),
                'hizb': verse.get('hizb_number', 1),
                'rub_hizb': verse.get('rub_el_hizb_number', 1)
            }

        time.sleep(0.1)

    print(f"Fetched metadata for {len(metadata)} verses")
    return metadata

def fetch_indopak_page_mapping():
    """
    Fetch IndoPak-specific page mapping.
    Note: Quran.com uses standard Madani pages. For IndoPak layouts,
    we need to calculate based on verse counts per page.
    """
    print("Creating IndoPak page mappings...")

    # IndoPak 16-line layout has approximately 848 pages
    # IndoPak 15-line layout has approximately 611 pages
    # These are approximations - exact mapping requires a reference mushaf

    # For now, we'll use a proportional mapping based on verse positions
    # The actual page boundaries should be verified against a physical mushaf

    # Total verses in Quran: 6236
    total_verses = 6236

    # 16-line layout: ~848 pages, ~7.4 verses per page average
    pages_16line = 848
    verses_per_page_16 = total_verses / pages_16line

    # 15-line layout: ~611 pages, ~10.2 verses per page average
    pages_15line = 611
    verses_per_page_15 = total_verses / pages_15line

    return {
        '16line': {
            'total_pages': pages_16line,
            'avg_verses_per_page': verses_per_page_16
        },
        '15line': {
            'total_pages': pages_15line,
            'avg_verses_per_page': verses_per_page_15
        }
    }

def create_page_mapping_indopak(verses, total_pages):
    """
    Create page mapping for IndoPak layout.
    This distributes verses proportionally across pages.
    For accurate mapping, use a reference IndoPak mushaf.
    """
    if not verses:
        return {}

    total_verses = len(verses)
    verses_per_page = total_verses / total_pages

    mapping = {}
    current_page = 1
    page_start_idx = 0

    for i, verse in enumerate(verses):
        # Check if we should start a new page
        expected_page = int(i / verses_per_page) + 1

        if expected_page > current_page and expected_page <= total_pages:
            # End current page
            mapping[str(current_page)] = {
                'start': {
                    'surah': verses[page_start_idx]['surah'],
                    'ayah': verses[page_start_idx]['ayah']
                },
                'end': {
                    'surah': verses[i-1]['surah'],
                    'ayah': verses[i-1]['ayah']
                }
            }
            current_page = expected_page
            page_start_idx = i

    # Don't forget the last page
    if page_start_idx < total_verses:
        mapping[str(current_page)] = {
            'start': {
                'surah': verses[page_start_idx]['surah'],
                'ayah': verses[page_start_idx]['ayah']
            },
            'end': {
                'surah': verses[-1]['surah'],
                'ayah': verses[-1]['ayah']
            }
        }

    return mapping

def add_page_juz_to_verses(verses, metadata, layout_pages):
    """Add page and juz information to verses based on layout."""
    # For IndoPak, we'll calculate page numbers proportionally
    total_verses = len(verses)

    for i, verse in enumerate(verses):
        key = f"{verse['surah']}:{verse['ayah']}"

        # Get juz from metadata (same across all layouts)
        meta = metadata.get(key, {})
        verse['juz'] = meta.get('juz', 1)

        # Calculate page for this layout
        page = int((i / total_verses) * layout_pages) + 1
        page = min(page, layout_pages)  # Clamp to max pages
        verse['page'] = page

    return verses

def main():
    output_dir = '/Users/mohammeda/Claude Projects/quran/QuranApp/QuranApp/Resources'

    # Step 1: Fetch IndoPak text
    verses = fetch_indopak_text()
    if not verses:
        print("ERROR: Failed to fetch verses")
        return

    # Step 2: Fetch metadata (juz, hizb info)
    metadata = fetch_verse_metadata()

    # Step 3: Create 16-line layout version
    print("\nCreating 16-line layout data...")
    verses_16line = add_page_juz_to_verses(
        [v.copy() for v in verses],
        metadata,
        848
    )

    with open(f'{output_dir}/quran_text_indopak.json', 'w', encoding='utf-8') as f:
        json.dump(verses_16line, f, ensure_ascii=False, indent=2)
    print(f"Saved {len(verses_16line)} verses to quran_text_indopak.json")

    # Step 4: Create page mappings
    print("\nCreating page mappings...")

    # 16-line mapping
    mapping_16line = create_page_mapping_indopak(verses_16line, 848)
    with open(f'{output_dir}/page_mapping_indopak_16line.json', 'w', encoding='utf-8') as f:
        json.dump(mapping_16line, f, ensure_ascii=False, indent=2)
    print(f"Saved {len(mapping_16line)} page mappings (16-line)")

    # 15-line mapping
    verses_15line = add_page_juz_to_verses(
        [v.copy() for v in verses],
        metadata,
        611
    )
    mapping_15line = create_page_mapping_indopak(verses_15line, 611)
    with open(f'{output_dir}/page_mapping_indopak_15line.json', 'w', encoding='utf-8') as f:
        json.dump(mapping_15line, f, ensure_ascii=False, indent=2)
    print(f"Saved {len(mapping_15line)} page mappings (15-line)")

    # Also save a 15-line text version
    with open(f'{output_dir}/quran_text_indopak_15line.json', 'w', encoding='utf-8') as f:
        json.dump(verses_15line, f, ensure_ascii=False, indent=2)

    print("\nDone! Created:")
    print(f"  - quran_text_indopak.json (16-line layout, 848 pages)")
    print(f"  - quran_text_indopak_15line.json (15-line layout, 611 pages)")
    print(f"  - page_mapping_indopak_16line.json")
    print(f"  - page_mapping_indopak_15line.json")

if __name__ == '__main__':
    main()
