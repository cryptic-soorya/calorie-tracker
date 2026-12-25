# Surplus — Progress

> Single source of truth for "where are we?". Claude Code updates this after **every** task (see CLAUDE.md).
> Task IDs = `Phase.Task` from `PLAN.md` (e.g. `2.6` = Phase 2, task 6). Feature IDs (F2, W1, G8…) refer to `PRD.md`.
> Legend: `[ ]` todo · `[~]` in progress / partly done · `[x]` done and builds · `[!]` blocked (say why in Known issues)

**Current phase:** 1 — Foundation (Phase 0 manual items 0.3, 0.5, 0.7–0.9 still open)
**Next task:** 1.11 (and your Phase 0 leftovers: 0.3, 0.5, 0.7–0.9)
**Last on-phone build:** —
**Build expires:** —

---

## Phase 0 — Setup (by hand)
- [x] 0.1 Create Xcode project (SwiftUI + SwiftData + Swift Testing)
- [x] 0.2 Bundle ID `com.soorya.surplus` (locked forever)
- [ ] 0.3 Personal Team signing, automatic
- [x] 0.4 Deployment target iOS 27.0
- [ ] 0.5 Developer Mode on, first run on the iPhone, profile trusted
- [x] 0.6 `git init` + `.gitignore`
- [ ] 0.7 Gemini API key from AI Studio (kept out of git)
- [ ] 0.8 INDB Excel downloaded into `tools/`
- [ ] 0.9 Space Grotesk + Inter fonts in `Resources/Fonts/` + `UIAppFonts`
- [x] 0.10 PRD / PLAN / CLAUDE / PROGRESS in repo root

## Phase 1 — Foundation and manual logging
- [x] 1.1 DesignSystem: Theme tokens, Typography, RingView, GlassCard, StaggeredAppear, Haptics
- [x] 1.2 SwiftData models + ModelContainer
- [x] 1.3 GoalCalculator + tests
- [x] 1.4 Onboarding (3 screens)
- [x] 1.5 RootTabView (glass tab bar, 5 slots)
- [x] 1.6 TodayView (rings, remaining, meals, empty states)
- [x] 1.7 Manual add / edit / delete / move items
- [x] 1.8 PortionUnits (Indian units → grams)
- [x] 1.9 Weight logging
- [x] 1.10 Water card (W1, W2, W4)
- [ ] 1.11 GoalStatusEvaluator + PaceTick + miss red (G8) + tests
- [ ] ✅ Exit check: installed on phone, manual logging works

## Phase 2 — AI photo logging
- [ ] 2.1 MealAnalysis structs + JSON schema
- [ ] 2.2 KeychainStore + Settings (API key, model, test connection)
- [ ] 2.3 GeminiProvider.analyze
- [ ] 2.4 GeminiProvider.listModels
- [ ] 2.5 CaptureFlow (camera + picker + hint)
- [ ] 2.6 ReviewSheet (edit items, confidence, units, oil toggle)
- [ ] 2.7 Clarifying-question chips → re-estimate
- [ ] 2.8 Save photo + MealEntry
- [ ] 2.9 Text logging
- [ ] 2.10 Favourites / recents / usual meals / copy from yesterday
- [ ] ✅ Exit check: 10 real meals tested, results noted in `tools/ai-eval.md`

## Phase 3 — Supplements and reminders
- [ ] 3.1 Supplement CRUD + seed (Creatine, Multivitamin, Whey)
- [ ] 3.2 ReminderScheduler + action categories (Taken / Snooze / +250 ml)
- [ ] 3.3 Notification action handling (app killed too)
- [ ] 3.4 Today checklist + streaks
- [ ] 3.5 Water reminders (skip when on pace)
- [ ] 3.6 ProvisioningInfo: expiry countdown + rebuild reminder
- [ ] ✅ Exit check: "Taken" from lock screen shows in app

## Phase 4 — Coach chat
- [ ] 4.1 ChatMessage + CoachView
- [ ] 4.2 CoachContextBuilder
- [ ] 4.3 Multi-turn Gemini chat
- [ ] 4.4 Action proposals → confirm cards
- [ ] 4.5 Gap-filler quick prompt
- [ ] 4.6 Clear history
- [ ] ✅ Exit check: chat-logged meal appears on Today

## Phase 5 — Data safety
- [ ] 5.1 Export JSON + CSV
- [ ] 5.2 Import (merge / replace)
- [ ] 5.3 Auto-backup to Files, keep 5
- [ ] 5.4 Round-trip test
- [ ] ✅ Exit check: backup visible in Files → On My iPhone → Surplus

## Phase 6 — On-device fallback
- [ ] 6.1 OnDeviceProvider (FoundationModels + image input)
- [ ] 6.2 Auto-fallback on 429 / offline + banner
- [ ] 6.3 Private mode toggle
- [ ] ✅ Exit check: airplane-mode photo analysis works

## Phase 7 — Progress and polish
- [ ] 7.1 Progress charts (kcal, protein, weight trend, streaks, hit/miss dots)
- [ ] 7.2 INDB grounding
- [ ] 7.3 Custom water containers (W3)
- [ ] 7.4 Evening gap nudge + day-close summary
- [ ] 7.5 Barcode + Open Food Facts
- [ ] 7.6 Weekly AI review

## Phase 8 — Widgets and Siri
- [ ] 8.1 Widget extension + App Group (by hand) — **export a backup first**
- [ ] 8.2 Migrate store to App Group container
- [ ] 8.3 Rings widget + lock-screen widget
- [ ] 8.4 Interactive widget buttons (creatine, +250 ml)
- [ ] 8.5 Shortcuts
- [ ] 8.6 Optional: HealthKit, Face ID, adaptive targets

---

## Decisions log
| Date | Decision | Why |
|---|---|---|
| 2026-12-14 | Native SwiftUI app, free Personal Team, rebuild every 7 days | ₹0, full control of data |
| 2026-12-14 | Gemini free tier primary, Apple on-device model fallback | Best Indian-food recognition for free; offline/private backup |
| 2026-12-14 | Model ID is a setting, never hard-coded | Gemini models get retired (2.5 shut down Oct 2026) |
| 2026-12-14 | Monochrome design (#1F1F1F → #FFFFFF), Space Grotesk + Inter | Clean, not "AI slop"; brightness separates data |
| 2026-12-14 | Red (#FF5A5F) only for real misses (after day close / past days); pace tick during the day | Red at noon would be noise; keeps red meaningful |
| 2026-12-14 | Water logging is P0 | Needed daily from day one |
| 2026-12-14 | Local notifications only, no push | Personal Team can't sign push; all reminders are computed on the phone anyway |
| 2026-12-14 | `Supplement.colorName` → `symbolName`; `FoodItem` gained `sortIndex` + `assumptions`; no `DayLog` model | Monochrome UI has no hues; SwiftData arrays are unordered; day totals are computed |
| 2026-12-14 | App renamed Thali → **Surplus**, bundle ID `com.soorya.surplus` | Fits gain-mode goal; done before the Xcode project existed, so nothing to migrate |

## Known issues / blockers
- 1.10: the water card has not been seen or tapped by hand yet (build + logic tests only). The +500 ml training-day bonus (W4) is not applied: the app has no way to mark a training day. The target can only be set during onboarding.
- 1.9: the weight screens have not been tried by hand yet (build + logic tests only). Logging a new weight does not recalculate calorie, protein or water targets.
- 1.7: the editor has not been tried by hand yet (build + logic tests only). Changing the weight does not rescale calories/macros; per-unit scaling can build on 1.8.
- 1.8: unit weights are estimates, not yet checked against a kitchen scale. No unit picker in the UI yet (planned with the ReviewSheet, 2.6). The `cookingFat` setting is not editable yet (planned with the ReviewSheet, 2.6).
- 0.3: project has automatic signing but **no Team selected** — pick your Personal Team in Xcode (Surplus target → Signing & Capabilities) before running on the phone.
- Typography uses `SpaceGrotesk-SemiBold` / `Inter-Regular` PostScript names; falls back to system font until 0.9 fonts are added. Check names in Font Book then.
- Today has no fibre bar (the mockup shows one): `Goal` stores no fibre target. Adding one is a small model change if wanted.
- Project file was hand-written (no generator available) at Soorya's request; if Xcode shows any oddity on open, tell Claude.

## Rebuild log
| Date | Built from commit | Notes |
|---|---|---|
| | | |

## Session log
<!-- newest first: YYYY-MM-DD · task ID · what changed · files touched -->
2026-12-25 · 1.10 · Water card on Today (W1, W2, W4 target): one segment per 250 ml of target, +250 / +500 / undo, haptic; 4 tests; build + tests pass · Surplus/Services/WaterStore.swift, Surplus/Features/Today/{WaterCard,DayContentView}.swift, SurplusTests/WaterStoreTests.swift
2026-12-25 · 1.9 · Weight logging (G4) on the Progress tab: list with change since previous weigh-in, add/edit/delete sheet, one entry per day; 5 tests; build + tests pass · Surplus/Services/WeightStore.swift, Surplus/Features/Progress/{ProgressTabView,WeightRow,WeightSheet}.swift, Surplus/App/RootTabView.swift, SurplusTests/WeightStoreTests.swift
2026-12-23 · 1.8 · PortionUnits: 11 units → grams with per-food overrides matched on the dish name's last word (F5); tests; build + tests pass · Surplus/Services/Nutrition/PortionUnits.swift, SurplusTests/PortionUnitsTests.swift
2026-12-22 · 1.7 · Manual food editing: "Add food" button, tappable food rows in meal cards, editor sheet (name, portion, macros, weight, meal picker, delete); MealStore handles add/move/delete and removes empty meals; 6 tests; build + tests pass (UI not yet tried by hand) · Surplus/Services/{MealStore,ItemDraft}.swift, Surplus/Features/Today/{ItemEditorSheet,MealCard,DayContentView}.swift, SurplusTests/MealStoreTests.swift
2026-12-22 · 1.6 (+0.6) · TodayView: double calorie/protein ring, to-go, carbs/fat bars, meal cards, empty state, refreshes on new day; DaySummary + 3 tests; removed the old PlaceholderView; .gitignore gained Xcode + .DS_Store entries; build + tests pass, layout checked in simulator screenshots (not on a phone) · Surplus/Features/Today/*, Surplus/Services/DaySummary.swift, Surplus/App/{RootTabView,PlaceholderView}.swift, SurplusTests/DaySummaryTests.swift, .gitignore
2026-12-15 · 1.5 · RootTabView with floating Liquid Glass bar (Today/Coach/Progress/Stack + raised white camera button with 2.4 s halo); placeholder tabs + camera sheet; AppRootView now shows RootTabView; build + tests pass (not yet checked by eye) · Surplus/App/{AppTab,CameraButton,FloatingTabBar,TabPlaceholderView,RootTabView,AppRootView}.swift
2026-12-15 · 1.4 · Onboarding (body → goal → editable targets) creating UserProfile + Goal + first WeightEntry; AppRootView gate on @Query<UserProfile>; StepperRow + PrimaryButtonStyle in DesignSystem; 4 tests; build + tests pass (not yet checked by eye on a device/simulator) · Surplus/Features/Onboarding/*, Surplus/App/AppRootView.swift, Surplus/App/SurplusApp.swift, Surplus/DesignSystem/StepperRow.swift, Surplus/DesignSystem/PrimaryButtonStyle.swift, SurplusTests/OnboardingViewModelTests.swift
2026-12-15 · 1.3 · GoalCalculator (Mifflin-St Jeor, activity factor, ±pace surplus, protein g/kg, 25% fat, carbs fill, water W4) + 8 tests; build + tests pass · Surplus/Services/GoalCalculator.swift, SurplusTests/GoalCalculatorTests.swift
2026-12-14 · 1.2 · 11 SwiftData models, SurplusSchema (container factory), container wired into SurplusApp, 3 model tests; build + tests pass · Surplus/Models/*, Surplus/App/SurplusApp.swift, SurplusTests/ModelsTests.swift
2026-12-14 · 1.1 · DesignSystem: Theme tokens, Typography, CountUpText, RingView, GlassCard, StaggeredAppear, Haptics; placeholder screen now showcases them; build passes · Surplus/DesignSystem/*, Surplus/App/PlaceholderView.swift
2026-12-14 · 0.1, 0.2, 0.4, 0.10 · Created Surplus.xcodeproj (SwiftUI, Swift 6, iOS 27.0, bundle ID com.soorya.surplus, Swift Testing target, synchronized folders), placeholder screen + smoke test; simulator build + test pass · Surplus.xcodeproj/, Surplus/, SurplusTests/, CLAUDE.md (simulator name)
2026-12-14 · pre-0.1 · Renamed app Thali → Surplus (bundle ID `com.soorya.surplus`, folder `Surplus/`, `SurplusApp`); no Xcode project existed yet · CLAUDE.md, PRD.md, PLAN.md, PROGRESS.md
