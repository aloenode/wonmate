# WonMate asset register

Checked 2026-12-06. This file records source, editable form, license knowledge and actual delivery evidence. The main agent acquired fonts; the independent design reviewer inspected the files and `pubspec.yaml`, but did not independently reproduce their download.

## Bundled typefaces

| Asset | Role and editable source | Provenance / rights | Verified scope |
|---|---|---|---|
| `assets/fonts/Manrope.ttf` (164,700 bytes) | English UI font; original TTF retained; family `Manrope` in pubspec | Main agent reports acquisition from Google Fonts. Canonical family reference: https://github.com/google/fonts/tree/main/ofl/manrope . Actual bundled notice says `Copyright 2018 The Manrope Project Authors (https://github.com/googlefonts/manrope)` and SIL Open Font License 1.1 | File and accompanying license read; no modification/subsetting performed by this reviewer |
| `assets/fonts/NotoSansKR.ttf` (10,414,588 bytes) | Korean fallback; original TTF retained; family `NotoSansKR` in pubspec | Main agent reports acquisition from Google Fonts. Canonical family reference: https://github.com/google/fonts/tree/main/ofl/notosanskr . Bundled notice says `Copyright 2014-2021 Adobe (http://www.adobe.com/), with Reserved Font Name 'Source'` and SIL OFL 1.1 | File and accompanying license read; no modification/subsetting performed by this reviewer |
| `assets/fonts/Manrope-OFL.txt` | Original copyright/license notice | SIL OFL 1.1 | Present, 4,387 bytes |
| `assets/fonts/NotoSansKR-OFL.txt` | Original copyright/license notice | SIL OFL 1.1 | Present, 4,388 bytes |

OFL permits use, embedding and redistribution with software under its terms, including preserving copyright and license notices, and does not permit selling the fonts by themselves. Reserved-name requirements matter if a modified derivative is created. These source files were retained unmodified. This is a reading of the included license, not a legal certification.

The observed pubspec declares the TTF files as fonts. At this review it did not declare the two OFL text files as assets. Font registration alone does not evidence that font copyright/license text is present in a binary distribution. The main agent was asked to preserve these notices in the delivered app/bundle (for example included distribution notices or a licensed-assets registry). Source-file presence, runtime rendering and binary notice packaging are separate checks.

## Brand and UI assets

| Asset | Original / derivative | Usage and rights scope |
|---|---|---|
| WonMate wordmark and green palette | Existing project identity retained, based on 2026-11-19 design manifest | Internal project assets. No third-party logo, mascot or branded app artwork inserted |
| App UI and simple brand symbol | Editable Flutter widget source in `lib/ui/` | Source-based geometry and text; not a raster screenshot falsely described as editable design |
| Material UI symbols | Flutter SDK-provided icons via `uses-material-design: true` | SDK/package notices remain part of platform delivery. No downloaded third-party icon set added by this reviewer |
| Official guide content | Curated JSON text, source-linked | Content provenance and applicability are owned by `CONTENT_EVIDENCE.md`; this register does not turn a public URL into a grant to copy all source material |

## Reference materials and output images

| Material | Source / capture | Use and limits |
|---|---|---|
| Todoist Today screenshot, embedded official guide | https://www.todoist.com/help/todoist/get-started/plan-your-day-with-the-today-view-UVUXaiSs ; seen in Chrome on 2026-12-06 | Internal visual observation only. Download/export stalled; no local source image is claimed. No Todoist artwork is included in the app |
| Expatrio Journey and Enroly task flow | URLs and collection scope in `docs/design/DESIGN.md` | Flow analysis from official descriptions/actual-use guide; not newly obtained visual assets |
| `docs/validation/screenshots/01-onboarding-en.png` | Running WonMate app, main-agent capture | Reviewer inspected actual 390 × 844 execution screenshot; reflects pre-font-rebuild appearance |
| `docs/validation/screenshots/02-next-en.png` | Running WonMate app, main-agent capture | Actual 390 × 844 image inspected; temporary hover tooltip noted for final recapture |
| `docs/validation/screenshots/03-guide-detail-en.png` | Running WonMate app, main-agent capture | Actual 390 × 844 image inspected; lower detail content outside this viewport not visually verified by this single image |
| Wireframes in `docs/design/DESIGN.md` | Original text wireframes | Editable structural design record; high-fidelity evidence is the running Flutter UI |
| Separate Figma design `cREg6t7zCzZwepxfAQkD8Z` | [Four main app states](https://www.figma.com/design/cREg6t7zCzZwepxfAQkD8Z?node-id=4-264), authored 2026-12-06 | Editable text, components, instances, variables and auto layout; no flattened UI image. Original project file remains unchanged. Only generic public app content was sent |
| Material 3 library icon components in new Figma file | Connected Material 3 Design Kit library; actual component keys discovered before import | Editable library instances, no product photography or commercial app artwork. No library or license terms were republished or modified. Flutter delivery continues to use SDK icons |

No ZIP, copied stock illustration, AI bitmap, screenshot-as-app, third-party product logo or proprietary font was created or added by this reviewer. Later screenshots must identify the build/version that produced them; a code or font change requires new screenshots before claiming its appearance was reviewed.

## Final packaging verification by main agent

Checked 2026-12-06 after final release builds. `pubspec.yaml` includes both OFL text assets; `lib/main.dart` registers their text with `LicenseRegistry`, and Settings opens the license page. Android APK ZIP inspection found all four exact TTF/OFL files. Windows and Web asset folders also contain them. Copies are supplied in `release/licenses/`. This closes the earlier notice-packaging concern; it is not a claim of third-party legal certification.

`assets/images/wonmate-mark.svg` is the editable original of the project's simple direction-arrow brand mark. Derived web PNGs, Windows ICO and Android vector XML (`android/app/src/main/res/drawable/wonmate_icon.xml`) replace generated Flutter launcher defaults. No stock image or external logo was used. The runtime header uses Flutter geometry with the same direction mark.

Screenshots `02` through `12` are final 0.1.0 web-release execution captures with local font assets. `02` now has `Whole journey` and no hover tooltip; the earlier table describes the earlier review image. `08`/`09` are Korean phone states, `10` is 1280×900, `11`/`12` are 320×740. `01` remains a clearly identified pre-font onboarding capture. The final design review records the actual subset independently viewed.
