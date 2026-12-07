# WonMate design and UX decisions

Checked 2026-12-06. This is the product-specific design plan and independent design review record. The Product Brief in `docs/project/PRODUCT_BRIEF.md` is authoritative. Live screenshots are the high-fidelity implementation evidence; a separate editable Figma file supplies design source. Existing 2026-11-19 Figma metadata was read initially. The later Figma API check below also read the actual original file without edits.

## Product purpose and boundaries

Help a student discover the next useful preparation task, understand the official process, perform the real-world action, and keep their place. Current MVP has local, curated official guidance and rule-based matching. It has no generative AI, university integration, background reminders, counsellors, fake notices or synthetic administrative answers. The design must describe these limits in the places where they change the student's decision, without technical explanations throughout the experience.

The UI supports English and Korean. A student who does not yet know their programme, duration or school must still be able to make a plan with explicit unknowns. Dates set in this app are personal targets, not inferred legal deadlines. Student-marked completion is not institutional acceptance.

## Reference evidence and collection scope

### R-01: Todoist Today, official help guide

- URL: https://www.todoist.com/help/todoist/get-started/plan-your-day-with-the-today-view-UVUXaiSs
- Checked 2026-12-06. Guide states last update 2026-11-27. Browser locale redirected to the Korean version.
- Read the official guide, mobile rescheduling steps, date filtering rule, and visually inspected the embedded Today screenshot in Chrome. In that screenshot the work is presented as compact text rows, completion circles, separators and sparse priority colour. A title and task count establish the current scope. The observed screenshot is a desktop app screenshot; it is not evidence of testing Todoist's installed mobile app.
- Apply: actionable verbs, a small priority focus, task-level dates, compact list rows and easy completion reversal. Relevant requirements: next task, plan visibility, edit target date, preserve progress.
- Do not apply: red brand colour; arbitrary three-priority-task limit; points, productivity streaks; hiding all tasks without dates. Todoist's guide says undated tasks do not appear in Today/Upcoming; WonMate must keep them reachable in Next/Plan because a student may not know a date yet.
- Collection limitation: a `pageAssets.bundle` request to preserve the observed official image stalled and was interrupted. The image was visually inspected but no local reference-image export is claimed. No private user browser content was used. Source research tabs were not marked as deliverables.

### R-02: Expatrio StudyBuddy Journey, official product description

- URL: https://www.expatrio.com/sb/
- The earlier 2026-12-04 research in this chat read official page extracts describing profile questions, personalised Journey, programme search and the assistant. This session did not obtain a new rendered Journey screenshot. This is a product-flow reference, not a new visual inspection.
- Apply: matching preparation steps to the student's stage and keeping the next step legible. Do not copy the service branding, claim an AI assistant, show a fake progress integration, or include financial-service conversion in the local MVP.

### R-03: Enroly CAS Shield, university's actual-use guide

- URL: https://venue.royalholloway.ac.uk/studying-here/international-students/visas-and-immigration/before-you-arrive/enroly-cas-shield/
- The earlier 2026-12-04 research read the actual task sequence, required tasks, documents and status updates. No new authenticated CAS Shield screen was opened. This is an operational-flow reference, not a visual screenshot claim.
- Apply: clear task completion meaning, task-specific source and condition information, state continuity. Do not copy institutional approval states, university chat or automatic visa tracking when those connections do not exist.

### R-04: Flutter official accessibility and responsive guidance

- https://docs.flutter.dev/ui/accessibility/ui-design-and-styling
- https://github.com/flutter/agent-plugins/blob/main/skills/flutter-build-responsive-layout/SKILL.md
- Read the official font-scaling guide and the complete responsive-layout skill. Apply flexible content height, available-width-based layout, constrained reading width, multiple input methods, no orientation locking. Official web documentation currently describes Flutter 3.50, while this app uses installed Flutter 3.44.2; rely on available APIs and actual analysis/build rather than assuming every newly documented feature exists.

This reference set is deliberately bounded. Only R-01 is a newly visually inspected third-party app screenshot. Do not report R-02/R-03 as new screenshot reviews or claim three commercial app screens were visually verified. The running WonMate screenshots below provide the local product's own high-fidelity evidence.

## Alternatives considered

| Direction | Merits | Cost/problem | Decision |
|---|---|---|---|
| AI chat first | Familiar question entry | Implies unavailable generation; asks the student to formulate an unknown question; weak journey overview | Exclude from current MVP |
| Dashboard of category cards | Broad discoverability | Equal visual weight, needless repetition, landing-page-like screen, small-screen scrolling | Use categories only within Guides |
| Next action + stage plan + source-first detail | Direct connection to actual task; retains context; works with local authoritative guidance | Requires careful task applicability and completion definitions | Selected |

## Visual system

Preserve the existing WonMate palette rather than change the brand during implementation. Spend visual emphasis on the next task and the real primary action. The same screen must remain quiet enough for long administrative text.

| Token | Value | Role |
|---|---|---|
| Primary | `#17685B` | Main action, active navigation, focus |
| Ink | `#183E3A` | Body and headings |
| Mint | `#DCEFE4` | Selected stage or navigation, limited emphasis |
| Paper | `#FAFBF7` | App surface |
| Line | `#DCE3DB` | Sections and input bounds |
| Muted | `#576A63` | Secondary text, still readable |
| Warning | `#855B21` | Genuine uncertainty, missing condition or stale source |

- Typeface plan: Manrope for English, Noto Sans KR for Korean fallback, matching the earlier design. Font acquisition and license packaging are owned by the main agent; do not claim these fonts are shipped until the asset/license files and `pubspec.yaml` are verified. System fallback is preferable to a broken network-dependent font.
- Type scale: 32/27 headings, 21 section title, 16 primary body/action, 14 secondary body, 12 metadata. Body line height 1.5–1.6. Large text must wrap rather than be clamped.
- Spacing: 4/8/12/16/24/32. Content padding 24 on a normal phone, reducible only when necessary on narrow screens. List dividers encode task boundaries; not every paragraph needs a card.
- Corners around 10 px for controls; no pill-shaped cards, gradients, glass, drop shadows, decorative emoji or sparkle identity. Selection shape has a purpose and is not only colour.
- Icon family: consistent Material outline symbols where they clarify category or action. Brand uses the existing wordmark direction rather than inventing a new mascot.
- Main controls at least 48 logical pixels as an implementation target. Small icon-only actions require a readable semantic label and adequate hit area.

## Information architecture and wireframes

The phone has three destinations: Next, Plan, Guides. Profile/settings is available from the top bar. A desktop window can use a sidebar while keeping task text at a constrained readable width. Window width—not a hardware label—determines the transition.

```text
FIRST USE                   NEXT                        TASK DETAIL
WonMate      EN / 한국어     WonMate          Profile    Back                 More
Clear start                 Your next step              Task title
Where are you?              Stage / context             Applies when / needs check
( ) Before arrival          [single next task]          What to prepare
( ) Settling in             [Open task]                 1. Action
( ) Semester life           Personal targets            2. Action
Programme: Not sure yet     Remaining relevant work     Official source · checked
Stay: Not sure yet          Done/total with meaning     Personal target / note
School/date (optional)      Next | Plan | Guides        Start / Mark done
[Build my plan]                                         State and undo path
```

```text
PLAN                        GUIDES                      EDIT / SETTINGS
My plan        Add task     Guides                      Your details / settings
Before | Settling | Term    Search                      Language / stage / type
To do / in progress         Topic filters               Optional school / date
Task row + state           Source-linked guide rows    Existing data retained
Personal target if set      Relevant conditions         Backup / restore
Completed (expandable)      No results + clear query    Reset with explicit confirm
```

The optional school label must not imply a live school connection. Stages and student types are real matching inputs; there is no redundant checkbox merely confirming that displayed text was seen. Mark done records the student's real-world judgment and remains reversible.

## Core flow and exception criteria

1. Choose stage; leave programme/duration unknown if necessary; optionally add school/arrival date; save.
2. See a relevant next task even when no personal date exists; inspect what must be checked and why.
3. Read the official process and source. Opening the external link does not change task completion.
4. Set In progress, note actual findings and optionally choose a personal target date.
5. Mark done after the real action. The label must distinguish student marking from institutional verification.
6. Change stage/profile or restart; previous task state and notes remain available.

Errors preserve input. Empty search gives a clear-query route. No eligible work gives a useful all-plan route, not a fake recommendation. Unknown duration does not silently mean short stay. No network does not block local reading; external links have the genuine connection dependency. Import/restore failures do not overwrite existing data. Destructive reset requires a concrete confirmation.

## Independent design review: current actual screenshot

Screenshot read: `docs/validation/screenshots/01-onboarding-en.png`, 390 × 844. Checked 2026-12-06. This is the app's real execution image provided by the main agent, not a mockup.

| Finding | Severity | Evidence / recommended action | State |
|---|---|---|---|
| Core stage choice is visually legible; no overlap or truncation in the observed viewport | Pass for this viewport only | Clear labels, generous hit rows, selected-language indication | Observed |
| Main action is at the bottom edge; its meaning/disabled reason is not yet visible without completing the choice | Minor pending interaction check | Test stage selection and ensure CTA can be reached when optional inputs/keyboard expand. Consider concise inline guidance if students cannot infer the requirement | Sent to main |
| Three full-width stage choices resemble cards, but they are actual radio options with title/subtitle and a wide target | Accept | A valid control grouping, not a reason to redesign into decorative pills | Observed |
| First-run copy is readable, but stronger product distinction depends on the next-task screen | Pending | Review Home/Plan/Detail execution images before final visual approval | Awaiting screenshots |
| Large-font, Korean, error and narrow-width views are not evidenced by this single image | Pending | Main QA should exercise these relevant states; do not extend the screenshot pass to them | Awaiting checks |

No Critical or proven Major visual defect was found in this single onboarding screenshot. This is not a final product or usability pass. Final screenshot findings and code revisions must be appended when additional execution evidence is available.

### Follow-up: Next and task detail

Checked 2026-12-06 with `view_image`: `02-next-en.png` and `03-guide-detail-en.png`, both 390 × 844. These are actual app execution screenshots captured before the newly registered bundled fonts were rebuilt. The image filenames are evidence identifiers, not proof of the later font build's appearance.

| Finding | Severity | Evidence / action | State |
|---|---|---|---|
| Next action has clear priority and an actionable task title | Pass for inspected viewport | One dark green next-action surface; other items use divided rows rather than identical competing cards | Observed |
| Hierarchy and whitespace are consistent across Home and Detail | Pass for inspected viewport | Palette retained; page title, explanation, steps and task rows have distinct weights; no text overlaps or horizontal truncation visible | Observed |
| The progress total's scope is not stated in the short visual label | Minor | Home shows current stage `Settling in` and `0 of 9 done`; the count is the full active plan. If participants interpret it as stage-only, label it `Whole journey` or equivalent. Do not alter the calculation merely to match a label | Sent to main |
| Capture retains a mouse-hover tooltip | Minor delivery issue | `02-next-en.png` contains a grey `Plan` tooltip over bottom navigation. Move pointer away and let the real tooltip close before final screenshots | Sent to main |
| Detail exposes applicability uncertainty and concrete numbered steps | Pass | Unknown profile conditions are not silently treated as eligible. Numbering is appropriate for ordered procedure, not decoration | Observed |
| Source, checked date and completion meaning sit lower in the scrollable detail | Pending interaction check | Code includes source and student-marked completion semantics. The initial screenshot alone cannot prove source-link reachability or completion understanding; scroll/reopen checks remain necessary | Main QA |
| Fixed bottom task action is clear and visually reachable | Pass for inspected viewport | Wide `Mark as done` button, separated from scroll area. Code uses SafeArea and can reopen/undo; it does not claim institutional approval | Observed screenshot + code |
| Font assets and licenses have now been acquired | Partial pass | Reviewer read actual OFL headers and verified `pubspec.yaml` registrations. Font-rendered screenshots and license inclusion in delivered binaries remain separate checks | Main final build |

No Critical or proven Major visual defect was found in these two images. The design is coherent with the selected next-action approach. This review does not establish effectiveness with real students or visual correctness in unobserved Korean, large-font, error and desktop states.

### Figma API availability check

On 2026-12-06, the official Figma connector successfully authenticated, created a read session, listed page `0:1` (`WonMate · 16 Design States`), and executed a read-only `use_figma` query on original frame `3:317` (`02 · Home · With data`, 390 × 844). The query counted 25 editable text layers. Manrope and Noto Sans KR families are available in the Figma runtime. No canvas node, style, variable, component or original-file content was changed.

Connection and original-file reading work. The main agent resolved the new-file destination using the existing project's confirmed destination and the user's explicit autonomous-work instruction. A separate file was then created successfully; the original file remained read-only throughout.

### Separate editable Figma delivery

[WonMate MVP · 2026-12-06 — four main states](https://www.figma.com/design/cREg6t7zCzZwepxfAQkD8Z?node-id=4-264)

The new file contains Next (`4:265`), Plan (`4:320`), Guide detail (`4:385`) and Profile (`4:429`), each 390 × 844. The main composition is `4:264`. A separate foundations area contains seven reusable main components: primary button, task row, notice, profile field, navigation item, header and journey choice. Instances have editable text and icon/selection properties. Imported icons come from the connected Material 3 library; no image is used as an editable screen substitute.

Structural readback confirmed 80 text layers, 51 instances, 74 auto-layout nodes and 185 nodes with variable bindings inside the composition. The file has 16 primitive and 9 semantic variables; semantic colours alias the primitives. All inspected text reports Manrope. Noto Sans KR is available for subsequent Korean design work; these four authored states are English, not a claimed Korean design delivery. Image-filled node count is zero.

One full-composition screenshot was rendered and visually inspected through the official Figma API. It shows readable hierarchy, divided task rows, a single priority surface, legible caution blocks and no overlapping text. Scrollable bodies are intentionally clipped at the 844 px viewport; their remaining editable content is retained below the fold. The Profile save button and detail evidence are therefore below the initial viewport. The screenshot download through the local shell failed because outbound Figma HTTPS was blocked; the supported inline screenshot response was used to inspect the render. No locally saved Figma PNG is claimed.

This is a source-aligned editable design, not a pixel-identical capture or runtime prototype. The imported library symbols, selected-navigation surface, spacing and some compact labels differ slightly from Flutter's platform rendering. Only generic application labels and publicly grounded preparation copy were sent; no personal notes, student identifiers, school accounts or private test records were included. Flutter remains the implementation and interaction evidence; Figma does not establish persistence, accessibility, source-link operation or institutional approval.

## Review checklist for the final run

- 320/390 px portrait, larger desktop and text scale at least 1.5; Korean and English.
- Long task title, note, source/condition text; keyboard and SafeArea.
- Setup → task → actual status change → date edit/removal → profile change → restart and restore.
- Done/Not needed/in progress remain distinct; no misleading 100% when only a subset was filtered.
- Source identification and checked date readable; no legal deadline invented from a personal target.
- Screen-reader naming, keyboard focus, targets, disabled/loading/error behavior checked at the level actually supported by the environment.
- Use real screenshots as high-fidelity evidence; keep the Flutter source as editable original.

## Final release screenshot follow-up

On 2026-12-06, the main agent supplied replacement release captures with bundled fonts. This reviewer directly opened `02-next-en.png`, `07-plan-offline-en.png` and `08-profile-ko.png` using `view_image` (390 × 844). The earlier pre-font observations above remain historical; these observations apply to the replacement files only.

| Screen | Direct observation | Judgment |
|---|---|---|
| `02-next-en.png` | `Whole journey` now states the progress count's scope. The transient Plan tooltip is absent. Manrope text, two-line priority title, task icons, supporting rows and bottom navigation are readable without overlap | Both earlier minor capture/label findings closed in this viewport; no Critical/Major visual defect observed |
| `07-plan-offline-en.png` | The three stage choices wrap naturally onto two rows. The selected stage remains distinct; the long residence task wraps within its row. Dividers, preparation notice and navigation remain separate | Clear stage-to-task relationship, no clipping or overlap in inspected viewport. The filename alone does not prove offline persistence; runtime evidence belongs to main QA |
| `08-profile-ko.png` | Korean headline, labels and descriptive copy are readable. Journey selection has an explicit radio state and surface. Unknown programme/stay remain `아직 미정`; optional details stay collapsed, and `내 상황 저장` is visible | The situation-to-plan setup purpose is clear. No Critical/Major visual defect observed. The lower local-storage explanation continues below the initial viewport and must remain scrollable |
| `09-next-ko.png` (390 × 844) | Directly opened after it became available. The Korean priority title, description, `전체 여정` count, supporting rows and three navigation labels fit their bounds. The next-action surface has clear visual priority | No observed overlap, missing glyph or task-purpose problem in this viewport |
| `10-wide-ko.png` (1280 × 900) | Directly opened after it became available. Navigation moves to a left rail, while task content stays in a readable centred column of approximately 712 px. Progress, priority action, divided tasks and journey rows retain a clear reading order | Confirms the selected wide-layout direction visually; no observed overlap or excessive text-line width. Lower journey content continues beyond the viewport |

The main agent reports the SVG/app icon assets and original OFL notices are included in the app bundle and `LicenseRegistry`. This closes the earlier packaging action according to main-agent implementation evidence; a screenshot alone does not verify binary inclusion. Across these five latest screenshots, no Critical/Major visual defect was observed. This review adds no claim of screen-reader, keyboard, 320 px, enlarged-text or real-student validation.
