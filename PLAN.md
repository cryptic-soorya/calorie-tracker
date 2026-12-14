# Surplus — Build Plan

> Read with `PRD.md` (what & why) and `CLAUDE.md` (rules for Claude Code).
> Each phase ends in something that **runs on the iPhone**. Each task is small enough for one Claude Code prompt.
> Track status in `PROGRESS.md` (task IDs like `1.3` refer to this file).
> Visual reference: https://claude.ai/artifact/LKEhWunfWKo4aR5S8YnU5D (Monochrome; tokens in PRD §6).

---

## 0. Architecture at a glance

```
┌────────────────────────── SwiftUI Views ──────────────────────────┐
│ TodayView · CaptureFlow · ReviewSheet · CoachView · ProgressView  │
│ WaterCard · GoalStatus (pace / hit / missed)                      │
│ SupplementsView · SettingsView · Onboarding                        │
└───────────────┬───────────────────────────────────────────────────┘
                │ @Observable view models / stores
┌───────────────▼───────────────────────────────────────────────────┐
│ Services                                                          │
│  FoodAIService ──► FoodAIProvider (protocol)                      │
│                     ├─ GeminiProvider  (URLSession REST, JSON)    │
│                     └─ OnDeviceProvider (FoundationModels)        │
│  NutritionDB (bundled INDB JSON → lookup by name/alias)           │
│  GoalCalculator · GoalStatusEvaluator · ReminderScheduler         │
│  BackupService (JSON export/import/auto) · KeychainStore          │
│  ProvisioningInfo (reads embedded.mobileprovision expiry)         │
│  BarcodeService (VisionKit) + OpenFoodFactsClient   [P1]          │
└───────────────┬───────────────────────────────────────────────────┘
                │
┌───────────────▼───────────────────────────────────────────────────┐
│ SwiftData models (on device)                                      │
│ UserProfile · Goal · DayLog · MealEntry · FoodItem · FoodTemplate │
│ Supplement · SupplementDose · WeightEntry · WaterEntry · ChatMsg  │
└───────────────────────────────────────────────────────────────────┘
```

**Stack**: Swift 6, SwiftUI, SwiftData, Swift Charts, PhotosUI, AVFoundation/`UIImagePickerController` for the camera, UserNotifications, FoundationModels, VisionKit, WidgetKit + App Intents (P1). **Zero third-party packages** (smaller attack surface, nothing to break on rebuild).

### Data model (first pass)

| Model | Key fields |
|---|---|
| `UserProfile` | heightCm, sex, birthYear, activityLevel, goalMode (gain/maintain/lose), weeklyPaceKg |
| `Goal` | kcal, proteinG, carbsG, fatG, waterMl, effectiveFrom (keep history, so old days keep old targets) |
| `MealEntry` | id, date, mealType, photoFilename?, source (photo/text/manual/barcode/template), items → [FoodItem], aiProvider, createdAt |
| `FoodItem` | name, localName?, portionText, grams, kcal, proteinG, carbsG, fatG, fiberG, cookingFat, confidence, nutritionSource (db/ai/manual/barcode) |
| `FoodTemplate` | name ("Usual breakfast"), items snapshot, useCount, lastUsed |
| `Supplement` | name, dose, unit, scheduleTimes [DateComponents], weekdays, isActive, colorName |
| `SupplementDose` | supplement, scheduledFor, takenAt?, status (taken/skipped/missed) |
| `WeightEntry` | date, kg |
| `WaterEntry` | date, ml, containerName? |
| `WaterContainer` | name, ml, sortOrder (P1) |
| `ChatMessage` | role, text, imageFilename?, proposedActions JSON?, createdAt |

Day totals are **computed** from `MealEntry` (not stored) so edits never leave totals out of sync.

### Folder layout (inside the Xcode project folder)
```
Surplus/
  App/            SurplusApp.swift, RootTabView.swift
  Models/         one file per @Model
  Services/
    AI/           FoodAIProvider.swift, GeminiProvider.swift, OnDeviceProvider.swift, Prompts.swift, MealAnalysis.swift
    Nutrition/    NutritionDB.swift, PortionUnits.swift
    ...           GoalCalculator.swift, ReminderScheduler.swift, BackupService.swift, KeychainStore.swift, ProvisioningInfo.swift
  Features/
    Today/  Capture/  Review/  Coach/  Progress/  Supplements/  Settings/  Onboarding/
  DesignSystem/   Theme.swift (colour tokens), Typography.swift, Ring.swift, PaceTick.swift, GlassCard.swift, StaggeredAppear.swift, Haptics.swift
  Resources/      indb.json, Fonts/ (SpaceGrotesk, Inter .ttf), Assets.xcassets
tools/            convert_indb.py (one-time Excel → JSON), sample-photos/
```

---

## Phase 0 — Setup (you, ~30 min, by hand)

Claude Code **should not** generate the `.xcodeproj`. You create it once in Xcode:

1. Xcode → File → New → Project → iOS **App**. Name `Surplus`, Interface **SwiftUI**, Storage **SwiftData**, Testing **Swift Testing**.
2. Bundle ID `com.soorya.surplus`. **Never change it later** (changing it = new app = data gone).
3. Signing & Capabilities → Team: your **Personal Team** → "Automatically manage signing".
4. Deployment target: **iOS 27.0**.
5. Plug in the iPhone → enable Developer Mode on the phone (Settings → Privacy & Security) → Run once. On the phone, trust the developer profile (Settings → General → VPN & Device Management).
6. `git init` in the project folder and add `.gitignore` (Xcode template: `xcuserdata/`, `DerivedData/`, `*.xcuserstate`, `Secrets.xcconfig`).
7. Get a Gemini API key from Google AI Studio (free, no billing). Note which Flash models your key can use in the AI Studio rate-limit page.
8. Download the **INDB** Excel (Indian Nutrient Databank, from Anuvaad Solutions' site) into `tools/`.
9. Download **Space Grotesk** and **Inter** (.ttf, Google Fonts, free OFL licence) into `Surplus/Resources/Fonts/`, then add them to Info.plist under "Fonts provided by application" (`UIAppFonts`). Claude Code can do the plist entry if you tell it the file names.
10. Put `PRD.md`, `PLAN.md`, `CLAUDE.md`, `PROGRESS.md` in the repo root, then start Claude Code there.

> Xcode 16+ uses **synchronized folders**: any `.swift` file Claude Code creates inside `Surplus/` is automatically part of the target. No `.pbxproj` editing needed.

✅ Exit: blank app runs on the phone.

---

## Phase 1 — Foundation and manual logging (P0)

1. `DesignSystem/` — `Theme` colour tokens (PRD §6.1), `Typography` (Space Grotesk/Inter helpers), `RingView` (animated draw-in + count-up number), `GlassCard`, `StaggeredAppear` modifier (rise + fade, 80 ms stagger, respects Reduce Motion), `Haptics`.
2. `Models/` — all SwiftData models above + `ModelContainer` setup in `SurplusApp`.
3. `GoalCalculator` — Mifflin-St Jeor + activity factor + mode surplus; protein g/kg; unit tests.
4. Onboarding (3 screens) → creates `UserProfile` + first `Goal`.
5. `RootTabView`: floating glass tab bar with Today · Coach · [Camera] · Progress · Stack (placeholders) — PRD §6.3.
6. `TodayView` — rings, remaining kcal, meal sections, empty states.
7. Manual add item sheet + edit/delete + move between meals.
8. `PortionUnits` — unit → grams table (katori 150 g, ladle 60 g, chapati 40 g, …), per-food overrides.
9. `WeightEntry` logging + simple list.
10. **Water** (W1, W2, W4): `WaterEntry` model, `WaterCard` with 12 segments, +250 / +500 / undo, target from `GoalCalculator`.
11. **Goal status** (G8, PRD §4.7): `GoalStatusEvaluator` (pure function: target, current, now, eating window, day-close time → onPace / behindPace / hit / missed) + unit tests; `PaceTick` on the rings; `miss` red only in the missed state.

✅ Exit: I can onboard, set goals, log food and water by hand, and see rings move, the pace tick, and red after day close. **Install on phone.**

---

## Phase 2 — AI photo logging (P0, the core)

1. `MealAnalysis.swift` — Codable structs matching PRD §5.2, plus the JSON schema used for Gemini's structured output.
2. `KeychainStore` + Settings field for the API key + model name + "Test connection" button.
3. `GeminiProvider.analyze(image:hint:)` — downscale to ≤1024 px, JPEG 0.7, base64 inline data, system prompt from `Prompts.swift`, `responseMimeType: application/json` + schema, timeout 30 s, typed errors (noKey, quota/429, network, decoding).
4. `GeminiProvider.listModels()` — fills the model picker in Settings.
5. `CaptureFlow` — camera + PhotosPicker → optional text hint ("this is kappa") → analysing state.
6. `ReviewSheet` — editable items, confidence badges, portion stepper with Indian units, oil toggle, live totals, Save.
7. **Clarifying questions UI** — question chips; answers are sent back with the previous analysis → re-estimate.
8. Save photo to disk (compressed) + `MealEntry` with items.
9. Text logging: "2 chapati, dal, omelette" → same pipeline without an image.
10. Favorites/recents + "Save as usual meal" (`FoodTemplate`) + one-tap re-log + copy from yesterday.

✅ Exit: photo of a Kerala lunch → reviewed → logged in < 20 s. Test with 10 real meals; note failures in `tools/ai-eval.md`.

---

## Phase 3 — Supplements and reminders (P0)

1. `Supplement` CRUD screen; seed Creatine 5 g, Multivitamin, Whey (inactive) on first launch.
2. `ReminderScheduler` — request permission; schedule repeating local notifications (`UNCalendarNotificationTrigger(repeats: true)`) per supplement time; notification **categories with actions**: supplements "Taken" / "Snooze 30 min", water "+250 ml". Keep total pending ≤ ~20 (iOS only keeps the 64 soonest).
3. Handle notification actions in a `UNUserNotificationCenterDelegate` → write `SupplementDose` even if the app was killed.
4. Today checklist card + streak counter.
5. Water reminders (S6): every 2 h 9 am–9 pm, rescheduled after each water log so they skip when on pace.
6. `ProvisioningInfo` — parse `embedded.mobileprovision` → `ExpirationDate`; show the countdown in Settings; schedule the "Rebuild Surplus tonight" notification 24 h before expiry.

✅ Exit: creatine reminder fires; "Taken" from the lock screen shows as done in the app.

---

## Phase 4 — Coach chat (P0)

1. `ChatMessage` storage + `CoachView` (bubbles, photo attach, typing indicator).
2. `CoachContextBuilder` — compact JSON of goals, today, last 3 days, supplements, top foods (PRD §5.4).
3. Gemini multi-turn chat (send the last ~12 messages + context).
4. **Action proposals**: the response schema includes an optional `actions[]` (logMeal, editItem, addWater, logSupplement) → rendered as confirm cards → executed only on tap.
5. Gap-filler quick prompt button: "What should I eat to hit today's target?"
6. Clear chat history.

✅ Exit: "I had 2 appam and egg roast" in chat → confirm card → logged.

---

## Phase 5 — Data safety (P0, do before trusting the app)

1. `BackupService.export()` → JSON (all models, photos referenced by filename) + CSV food log → share sheet.
2. `BackupService.import()` → validate version → merge or replace (ask).
3. Auto-backup to Documents on launch if > 3 days old, keep 5; enable `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` so they show in the Files app.
4. Round-trip test: export → delete everything → import → identical totals.

✅ Exit: backup visible in Files → On My iPhone → Surplus.

---

## Phase 6 — On-device fallback and private mode (P0/P1)

1. `OnDeviceProvider` using FoundationModels: check `SystemLanguageModel.default.availability`; `@Generable` versions of `MealAnalysis`; image attachment in the prompt (iOS 27 API — **check the exact signature in Xcode docs**).
2. Auto-fallback on Gemini 429/offline + banner.
3. Settings toggle **Private mode** (on-device only).

✅ Exit: airplane mode → photo still produces an (approximate) analysis.

---

## Phase 7 — Progress and polish (P1)

1. `ProgressView` — Swift Charts: kcal and protein vs target, weight with a 7-day moving average, streaks; 7/30/90-day ranges.
2. **INDB grounding**: `tools/convert_indb.py` → `Resources/indb.json` (name, aliases, per-100 g macros); `NutritionDB` fuzzy match; ReviewSheet shows an "INDB" vs "AI estimate" source badge.
3. Custom water containers (W3).
4. Smart 8 pm gap nudge (reschedule after every log); day-close summary notification with what was missed.
5. Barcode scanning (VisionKit `DataScannerViewController`) + Open Food Facts lookup.
6. Weekly AI review card.

---

## Phase 8 — Widgets and Siri (P1/P2)

1. Add Widget Extension target (by hand in Xcode) + **App Group** `group.com.soorya.surplus` (uses 1–2 more of the 10 free App IDs; fine).
2. Move the SwiftData store to the App Group container — **do this with a migration step that copies the existing store**, or data is lost.
3. Rings widget (small/medium) + lock-screen accessory widget.
4. Interactive widget buttons (App Intents): "Took creatine", "+250 ml water".
5. Shortcuts: "Log creatine", "Log water", "Calories left".
6. Optional: HealthKit (write weight/energy, read active energy), Face ID lock, adaptive targets.

> ⚠️ Phase 8.2 is the riskiest step for data. Export a backup first.

---

## The 7-day routine

1. Surplus sends "Rebuild tonight" 24 h before expiry.
2. Open the project on the Mac → plug in the phone (or same Wi-Fi with wireless debugging) → ⌘R.
3. Same bundle ID + same team = data untouched.
4. If it ever shows "Untrusted developer" or won't open: **do not delete it**, just rebuild.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Gemini free-tier limits shrink or a model is retired | Model name is a setting + `listModels()`; on-device fallback |
| Free-tier photos may be human-reviewed | Only food photos are sent; Private mode |
| Data loss on rebuild or App Group migration | Fixed bundle ID, auto-backups, export before risky changes |
| AI under-estimates Indian oil and portions | Oil toggle, clarifying questions, INDB grounding, personal eval log |
| Personal Team capability surprises (HealthKit/App Groups) | Those are isolated to Phase 8; test on a branch first |
