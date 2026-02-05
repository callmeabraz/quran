#!/usr/bin/env python3
"""
Convert Tanzil Quran XML to JSON format for the iOS app.
Adds page and juz information based on standard Madani mushaf layout.
"""

import xml.etree.ElementTree as ET
import json

# Standard Madani mushaf page mapping data
# Format: (surah, start_ayah, end_ayah, page, juz)
# This is the standard 604-page Madani layout

# Juz boundaries (surah, ayah) for each juz start
JUZ_BOUNDARIES = [
    (1, 1),    # Juz 1
    (2, 142),  # Juz 2
    (2, 253),  # Juz 3
    (3, 93),   # Juz 4
    (4, 24),   # Juz 5
    (4, 148),  # Juz 6
    (5, 82),   # Juz 7
    (6, 111),  # Juz 8
    (7, 88),   # Juz 9
    (8, 41),   # Juz 10
    (9, 93),   # Juz 11
    (11, 6),   # Juz 12
    (12, 53),  # Juz 13
    (15, 1),   # Juz 14
    (17, 1),   # Juz 15
    (18, 75),  # Juz 16
    (21, 1),   # Juz 17
    (23, 1),   # Juz 18
    (25, 21),  # Juz 19
    (27, 56),  # Juz 20
    (29, 46),  # Juz 21
    (33, 31),  # Juz 22
    (36, 28),  # Juz 23
    (39, 32),  # Juz 24
    (41, 47),  # Juz 25
    (46, 1),   # Juz 26
    (51, 31),  # Juz 27
    (58, 1),   # Juz 28
    (67, 1),   # Juz 29
    (78, 1),   # Juz 30
]

# Page boundaries - (page_number, (surah, ayah)) for page start
# This is a comprehensive page mapping for the Madani mushaf
PAGE_DATA = """1,1,1
2,2,1
3,2,6
4,2,17
5,2,25
6,2,30
7,2,38
8,2,49
9,2,58
10,2,62
11,2,70
12,2,77
13,2,84
14,2,89
15,2,94
16,2,102
17,2,106
18,2,113
19,2,120
20,2,127
21,2,135
22,2,142
23,2,146
24,2,154
25,2,164
26,2,170
27,2,177
28,2,182
29,2,187
30,2,191
31,2,197
32,2,203
33,2,211
34,2,216
35,2,220
36,2,225
37,2,231
38,2,234
39,2,238
40,2,243
41,2,249
42,2,253
43,2,258
44,2,261
45,2,265
46,2,270
47,2,275
48,2,282
49,2,283
50,3,1
51,3,10
52,3,16
53,3,23
54,3,30
55,3,38
56,3,46
57,3,53
58,3,62
59,3,71
60,3,78
61,3,84
62,3,92
63,3,101
64,3,109
65,3,116
66,3,122
67,3,133
68,3,141
69,3,149
70,3,154
71,3,158
72,3,166
73,3,174
74,3,181
75,3,187
76,3,195
77,4,1
78,4,7
79,4,12
80,4,15
81,4,20
82,4,24
83,4,29
84,4,34
85,4,38
86,4,45
87,4,52
88,4,60
89,4,66
90,4,75
91,4,80
92,4,87
93,4,92
94,4,95
95,4,102
96,4,108
97,4,114
98,4,122
99,4,128
100,4,135
101,4,141
102,4,148
103,4,155
104,4,163
105,4,171
106,4,176
107,5,1
108,5,6
109,5,10
110,5,14
111,5,18
112,5,24
113,5,32
114,5,37
115,5,42
116,5,46
117,5,51
118,5,58
119,5,65
120,5,71
121,5,77
122,5,83
123,5,90
124,5,96
125,5,104
126,5,109
127,5,114
128,6,1
129,6,9
130,6,19
131,6,28
132,6,36
133,6,45
134,6,53
135,6,60
136,6,69
137,6,74
138,6,82
139,6,91
140,6,95
141,6,102
142,6,111
143,6,119
144,6,125
145,6,132
146,6,138
147,6,143
148,6,147
149,6,152
150,6,158
151,7,1
152,7,12
153,7,23
154,7,31
155,7,38
156,7,44
157,7,52
158,7,58
159,7,68
160,7,74
161,7,82
162,7,88
163,7,96
164,7,105
165,7,121
166,7,131
167,7,138
168,7,144
169,7,150
170,7,156
171,7,160
172,7,164
173,7,171
174,7,179
175,7,188
176,7,196
177,8,1
178,8,9
179,8,17
180,8,26
181,8,34
182,8,41
183,8,46
184,8,53
185,8,62
186,8,70
187,9,1
188,9,7
189,9,14
190,9,21
191,9,27
192,9,32
193,9,37
194,9,41
195,9,48
196,9,55
197,9,62
198,9,69
199,9,74
200,9,80
201,9,87
202,9,94
203,9,100
204,9,107
205,9,112
206,9,118
207,9,123
208,10,1
209,10,7
210,10,15
211,10,21
212,10,26
213,10,34
214,10,43
215,10,54
216,10,62
217,10,71
218,10,79
219,10,89
220,10,98
221,10,107
222,11,1
223,11,9
224,11,18
225,11,27
226,11,38
227,11,50
228,11,61
229,11,72
230,11,82
231,11,89
232,11,98
233,11,109
234,11,118
235,12,1
236,12,7
237,12,15
238,12,23
239,12,31
240,12,38
241,12,44
242,12,53
243,12,64
244,12,70
245,12,79
246,12,87
247,12,96
248,12,104
249,13,1
250,13,6
251,13,14
252,13,19
253,13,29
254,13,35
255,13,43
256,14,6
257,14,11
258,14,19
259,14,28
260,14,35
261,14,43
262,15,1
263,15,16
264,15,32
265,15,52
266,15,71
267,15,91
268,16,1
269,16,7
270,16,15
271,16,27
272,16,35
273,16,43
274,16,55
275,16,65
276,16,73
277,16,80
278,16,88
279,16,94
280,16,103
281,16,111
282,16,119
283,17,1
284,17,8
285,17,18
286,17,28
287,17,39
288,17,53
289,17,64
290,17,74
291,17,82
292,17,90
293,17,99
294,17,109
295,18,1
296,18,9
297,18,17
298,18,23
299,18,28
300,18,35
301,18,46
302,18,54
303,18,60
304,18,71
305,18,76
306,18,84
307,18,98
308,19,1
309,19,12
310,19,26
311,19,39
312,19,52
313,19,65
314,19,77
315,19,96
316,20,13
317,20,38
318,20,52
319,20,65
320,20,77
321,20,88
322,20,99
323,20,114
324,20,126
325,21,1
326,21,11
327,21,25
328,21,36
329,21,45
330,21,58
331,21,73
332,21,82
333,21,91
334,21,102
335,22,1
336,22,6
337,22,15
338,22,24
339,22,31
340,22,39
341,22,47
342,22,56
343,22,65
344,22,73
345,23,1
346,23,18
347,23,28
348,23,43
349,23,60
350,23,75
351,23,90
352,23,105
353,24,1
354,24,11
355,24,21
356,24,28
357,24,32
358,24,37
359,24,44
360,24,54
361,24,59
362,24,62
363,25,1
364,25,12
365,25,21
366,25,33
367,25,44
368,25,56
369,25,68
370,26,1
371,26,20
372,26,40
373,26,61
374,26,84
375,26,112
376,26,137
377,26,160
378,26,184
379,26,208
380,27,1
381,27,14
382,27,23
383,27,36
384,27,45
385,27,56
386,27,64
387,27,77
388,27,89
389,28,6
390,28,14
391,28,22
392,28,29
393,28,36
394,28,44
395,28,51
396,28,60
397,28,71
398,28,78
399,28,85
400,29,1
401,29,14
402,29,24
403,29,31
404,29,46
405,29,53
406,29,64
407,30,6
408,30,16
409,30,25
410,30,33
411,30,42
412,30,51
413,31,1
414,31,12
415,31,20
416,31,29
417,32,1
418,32,12
419,32,21
420,33,1
421,33,7
422,33,16
423,33,23
424,33,31
425,33,36
426,33,44
427,33,51
428,33,55
429,33,63
430,34,1
431,34,8
432,34,15
433,34,23
434,34,32
435,34,40
436,34,49
437,35,4
438,35,12
439,35,19
440,35,31
441,35,41
442,36,1
443,36,13
444,36,28
445,36,41
446,36,55
447,36,71
448,37,1
449,37,25
450,37,52
451,37,77
452,37,103
453,37,127
454,37,154
455,38,1
456,38,17
457,38,27
458,38,43
459,38,62
460,38,84
461,39,7
462,39,13
463,39,22
464,39,32
465,39,41
466,39,48
467,39,57
468,39,68
469,39,75
470,40,8
471,40,17
472,40,26
473,40,34
474,40,41
475,40,50
476,40,59
477,40,67
478,40,78
479,41,1
480,41,12
481,41,21
482,41,30
483,41,39
484,41,47
485,42,1
486,42,11
487,42,16
488,42,23
489,42,32
490,42,45
491,42,52
492,43,11
493,43,23
494,43,34
495,43,48
496,43,61
497,43,74
498,44,1
499,44,19
500,44,40
501,45,1
502,45,14
503,45,23
504,45,33
505,46,6
506,46,15
507,46,21
508,46,29
509,47,1
510,47,12
511,47,20
512,47,30
513,48,1
514,48,10
515,48,16
516,48,24
517,48,29
518,49,5
519,49,12
520,50,1
521,50,16
522,50,36
523,51,7
524,51,31
525,51,52
526,52,15
527,52,32
528,53,1
529,53,27
530,53,45
531,54,9
532,54,28
533,54,50
534,55,17
535,55,41
536,55,68
537,56,17
538,56,51
539,56,77
540,57,4
541,57,12
542,57,19
543,57,25
544,58,1
545,58,7
546,58,12
547,58,22
548,59,4
549,59,10
550,59,17
551,60,1
552,60,6
553,60,12
554,61,6
555,61,14
556,62,6
557,63,5
558,64,1
559,64,10
560,65,1
561,65,6
562,65,12
563,66,6
564,66,12
565,67,12
566,67,30
567,68,17
568,68,43
569,69,9
570,69,35
571,70,11
572,70,40
573,71,11
574,71,28
575,72,14
576,73,1
577,73,20
578,74,18
579,74,48
580,75,20
581,76,6
582,76,26
583,77,20
584,78,1
585,78,31
586,79,16
587,79,46
588,80,23
589,81,15
590,83,7
591,84,1
592,85,11
593,87,1
594,89,1
595,90,12
596,93,1
597,96,1
598,99,1
599,102,1
600,105,1
601,108,1
602,111,1
603,113,1
604,114,1"""

def get_juz(surah, ayah):
    """Determine which juz a verse belongs to."""
    for i in range(len(JUZ_BOUNDARIES) - 1, -1, -1):
        juz_surah, juz_ayah = JUZ_BOUNDARIES[i]
        if (surah > juz_surah) or (surah == juz_surah and ayah >= juz_ayah):
            return i + 1
    return 1

def build_page_mapping():
    """Build a dictionary mapping (surah, ayah) to page number."""
    page_starts = []
    for line in PAGE_DATA.strip().split('\n'):
        parts = line.split(',')
        page = int(parts[0])
        surah = int(parts[1])
        ayah = int(parts[2])
        page_starts.append((page, surah, ayah))
    return page_starts

def get_page(surah, ayah, page_starts):
    """Get the page number for a given verse."""
    for i in range(len(page_starts) - 1, -1, -1):
        page, p_surah, p_ayah = page_starts[i]
        if (surah > p_surah) or (surah == p_surah and ayah >= p_ayah):
            return page
    return 1

def main():
    # Parse XML
    tree = ET.parse('/Users/mohammeda/Claude Projects/quran/quran-simple.xml')
    root = tree.getroot()

    page_starts = build_page_mapping()

    verses = []
    surahs = []

    # Surah metadata
    surah_names_english = [
        "Al-Fatihah", "Al-Baqarah", "Aal-E-Imran", "An-Nisa", "Al-Ma'idah",
        "Al-An'am", "Al-A'raf", "Al-Anfal", "At-Tawbah", "Yunus",
        "Hud", "Yusuf", "Ar-Ra'd", "Ibrahim", "Al-Hijr",
        "An-Nahl", "Al-Isra", "Al-Kahf", "Maryam", "Ta-Ha",
        "Al-Anbiya", "Al-Hajj", "Al-Mu'minun", "An-Nur", "Al-Furqan",
        "Ash-Shu'ara", "An-Naml", "Al-Qasas", "Al-Ankabut", "Ar-Rum",
        "Luqman", "As-Sajdah", "Al-Ahzab", "Saba", "Fatir",
        "Ya-Sin", "As-Saffat", "Sad", "Az-Zumar", "Ghafir",
        "Fussilat", "Ash-Shura", "Az-Zukhruf", "Ad-Dukhan", "Al-Jathiyah",
        "Al-Ahqaf", "Muhammad", "Al-Fath", "Al-Hujurat", "Qaf",
        "Adh-Dhariyat", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahman",
        "Al-Waqi'ah", "Al-Hadid", "Al-Mujadilah", "Al-Hashr", "Al-Mumtahanah",
        "As-Saff", "Al-Jumu'ah", "Al-Munafiqun", "At-Taghabun", "At-Talaq",
        "At-Tahrim", "Al-Mulk", "Al-Qalam", "Al-Haqqah", "Al-Ma'arij",
        "Nuh", "Al-Jinn", "Al-Muzzammil", "Al-Muddaththir", "Al-Qiyamah",
        "Al-Insan", "Al-Mursalat", "An-Naba", "An-Nazi'at", "Abasa",
        "At-Takwir", "Al-Infitar", "Al-Mutaffifin", "Al-Inshiqaq", "Al-Buruj",
        "At-Tariq", "Al-A'la", "Al-Ghashiyah", "Al-Fajr", "Al-Balad",
        "Ash-Shams", "Al-Layl", "Ad-Duha", "Ash-Sharh", "At-Tin",
        "Al-Alaq", "Al-Qadr", "Al-Bayyinah", "Az-Zalzalah", "Al-Adiyat",
        "Al-Qari'ah", "At-Takathur", "Al-Asr", "Al-Humazah", "Al-Fil",
        "Quraysh", "Al-Ma'un", "Al-Kawthar", "Al-Kafirun", "An-Nasr",
        "Al-Masad", "Al-Ikhlas", "Al-Falaq", "An-Nas"
    ]

    surah_translations = [
        "The Opening", "The Cow", "The Family of Imran", "The Women", "The Table Spread",
        "The Cattle", "The Heights", "The Spoils of War", "The Repentance", "Jonah",
        "Hud", "Joseph", "The Thunder", "Abraham", "The Rocky Tract",
        "The Bee", "The Night Journey", "The Cave", "Mary", "Ta-Ha",
        "The Prophets", "The Pilgrimage", "The Believers", "The Light", "The Criterion",
        "The Poets", "The Ant", "The Stories", "The Spider", "The Romans",
        "Luqman", "The Prostration", "The Combined Forces", "Sheba", "Originator",
        "Ya-Sin", "Those Who Set The Ranks", "The Letter Sad", "The Troops", "The Forgiver",
        "Explained in Detail", "The Consultation", "The Gold Adornments", "The Smoke", "The Crouching",
        "The Wind-Curved Sandhills", "Muhammad", "The Victory", "The Rooms", "The Letter Qaf",
        "The Winnowing Winds", "The Mount", "The Star", "The Moon", "The Beneficent",
        "The Inevitable", "The Iron", "The Pleading Woman", "The Exile", "She That Is Examined",
        "The Ranks", "The Congregation", "The Hypocrites", "The Mutual Disillusion", "The Divorce",
        "The Prohibition", "The Sovereignty", "The Pen", "The Reality", "The Ascending Stairways",
        "Noah", "The Jinn", "The Enshrouded One", "The Cloaked One", "The Resurrection",
        "The Human", "The Emissaries", "The Tidings", "Those Who Drag Forth", "He Frowned",
        "The Overthrowing", "The Cleaving", "The Defrauding", "The Sundering", "The Mansions of the Stars",
        "The Nightcomer", "The Most High", "The Overwhelming", "The Dawn", "The City",
        "The Sun", "The Night", "The Morning Hours", "The Relief", "The Fig",
        "The Clot", "The Power", "The Clear Proof", "The Earthquake", "The Courser",
        "The Calamity", "The Rivalry in World Increase", "The Declining Day", "The Traducer", "The Elephant",
        "Quraysh", "The Small Kindnesses", "The Abundance", "The Disbelievers", "The Divine Support",
        "The Palm Fiber", "The Sincerity", "The Daybreak", "The Mankind"
    ]

    # Makki surahs (revealed in Mecca)
    makki_surahs = {1, 6, 7, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 23, 25, 26, 27, 28, 29, 30, 31, 32, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 50, 51, 52, 53, 54, 56, 67, 68, 69, 70, 71, 72, 73, 74, 75, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 111, 112, 113, 114}

    for sura in root.findall('sura'):
        surah_num = int(sura.get('index'))
        surah_name_ar = sura.get('name')

        # Count verses
        verse_count = 0
        first_ayah_page = None

        for aya in sura.findall('aya'):
            ayah_num = int(aya.get('index'))
            text = aya.get('text')
            page = get_page(surah_num, ayah_num, page_starts)
            juz = get_juz(surah_num, ayah_num)

            if first_ayah_page is None:
                first_ayah_page = page

            verses.append({
                "surah": surah_num,
                "ayah": ayah_num,
                "text": text,
                "page": page,
                "juz": juz
            })
            verse_count += 1

        # Add surah metadata
        surahs.append({
            "number": surah_num,
            "nameArabic": surah_name_ar,
            "nameEnglish": surah_names_english[surah_num - 1],
            "nameTranslation": surah_translations[surah_num - 1],
            "versesCount": verse_count,
            "revelationType": "Makki" if surah_num in makki_surahs else "Madani",
            "startPage": first_ayah_page
        })

    # Build page mapping
    page_mapping = {}
    for page_num in range(1, 605):
        page_verses = [v for v in verses if v['page'] == page_num]
        if page_verses:
            page_mapping[str(page_num)] = {
                "start": {
                    "surah": page_verses[0]['surah'],
                    "ayah": page_verses[0]['ayah']
                },
                "end": {
                    "surah": page_verses[-1]['surah'],
                    "ayah": page_verses[-1]['ayah']
                }
            }

    # Save files
    output_dir = '/Users/mohammeda/Claude Projects/quran/QuranApp/QuranApp/Resources'

    with open(f'{output_dir}/quran_text.json', 'w', encoding='utf-8') as f:
        json.dump(verses, f, ensure_ascii=False, indent=2)

    with open(f'{output_dir}/surah_metadata.json', 'w', encoding='utf-8') as f:
        json.dump(surahs, f, ensure_ascii=False, indent=2)

    with open(f'{output_dir}/page_mapping.json', 'w', encoding='utf-8') as f:
        json.dump(page_mapping, f, ensure_ascii=False, indent=2)

    print(f"Created {len(verses)} verses")
    print(f"Created {len(surahs)} surahs")
    print(f"Created {len(page_mapping)} page mappings")

if __name__ == '__main__':
    main()
