# WonMate presentation assets

2026-12-07. Final presentation: 25 main slides, no agenda or supporting slides. One self-contained Reveal.js HTML and its Chromium print export PDF.

| Asset | Origin and use | Rights / treatment |
|---|---|---|
| `assets/hero.png` | Built-in image generation; campus arrival editorial illustration; cover | Original generated artwork, not a customer photograph. Prompt in `image-prompts.json`. Copied into this workspace from generated-images cache. |
| `assets/arrival.png` | Built-in image generation; airport arrival illustration; slide 2 | Original generated artwork. Prompt recorded. |
| `assets/campus.png` | Built-in image generation; students and university support staff; slide 25 | Original generated artwork. Prompt recorded. |
| `assets/preparation.png` | Built-in image generation; student planning illustration | Retained source asset, unused in final deck. |
| App screen PNG files | Existing WonMate 0.1.0 web execution screenshots in prior project delivery | Project-provided assets. App use is limited to slides 12–14. CSS crops magnify relevant details on slide 13; no artificial interface is passed off as an execution screenshot. |
| `assets/team.png` | Existing team introduction image supplied in application materials | Project-provided image. CSS crops only the photographs; names and concise roles are authored in HTML. No career duration or individual contribution ratio claimed. |
| SVG diagrams and icons | Authored in `build_deck.py`; editable HTML/SVG | Original simple geometry and project mark. Diagram text remains selectable. |
| WonMate mark | Existing project `assets/images/wonmate-mark.svg` | Existing identity retained. No third-party company logos imported. |
| Noto Sans KR | Existing unmodified TTF and OFL notice from the app asset bundle | Embedded unmodified in HTML. Full SIL OFL text included as an HTML license comment; source notice retained in assets. |
| Reveal.js 6.0.2 | Official npm package, compiled `dist/reveal.js`, `dist/reveal.css`, `dist/plugin/notes.js` | MIT notice included in HTML. Distribution metadata in `vendor/version.json`. |

## References consulted

- Samsara Q2 FY26 Investor Presentation, pages 1, 4, 6 visually inspected in this chat. Borrowed image scale and hierarchy only. No Samsara artwork appears in the deck: https://s29.q4cdn.com/853855404/files/doc_financials/2026/q2/Q2-FY26-Investor-Presentation-vFINAL-1.pdf
- YC pitch design article, legibility and one main idea per slide: https://www.ycombinator.com/blog/how-to-design-a-better-pitch-deck/
- Sequoia guide, problem-to-business narrative: https://sequoiacap.com/article/writing-a-business-plan
- Reveal.js official PDF export and initialization documentation: https://revealjs.com/pdf-export/ and https://revealjs.com/initialization/

## Source and delivery settings

Canvas 1600 × 900. Korean presentation copy in Noto Sans KR; screenshot text retains the app's original fonts. Original paper, mint, green and dark green palette retained. HTML contains CSS, JS, font and image bytes, with no required external requests. PDF is exported from that exact HTML using `?print-pdf`, background graphics on, no browser headers/footers, one slide per page. Small figure-source footers remain, with no reference-material slide.

Market source: Ministry of Education 2026 education statistics, KDI reproduction. Existing interview response set and project business/research sources are traceable in project documents and per-slide notes. Estimates and school expansion are presented as business proposals, not contracts or measured outcomes.
