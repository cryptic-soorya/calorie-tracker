# CLAUDE.md — Surplus (iOS calorie + supplement tracker)

You are helping Soorya build **Surplus**, a personal SwiftUI app for his iPhone 16 Pro Max.
Spec: `PRD.md`. Roadmap and tasks: `PLAN.md`. Status: `PROGRESS.md`. Read all three before your first task in a session, and start by telling Soorya which task is next according to `PROGRESS.md`.

## Who you're working with
- Final-year engineering student, comfortable with ideas, **new to Swift/iOS**.
- After every task, explain **what you changed and why** in plain language: which Swift/SwiftUI concepts were used (e.g. `@Observable`, `@Query`, `async/await`, `Codable`) and how the pieces connect. Short and concrete, no lectures.
- Mac: M4 MacBook Pro, 16 GB RAM. Builds and installs happen from Xcode on the Mac.

## How to work (important)
- **One task = one small, atomic change**, usually 1–3 files. Do the task from `PLAN.md` that you were given, then **stop** and summarise. Don't run ahead into the next task.
- If a task is ambiguous, ask one question before writing code.
- After each task: make sure it compiles (see Build below), then suggest a commit message.
- Update `PROGRESS.md` after every task: tick the box, add a one-line entry to the Session log (date, task ID, what changed, files touched), and note anything left half-done under Known issues. Don't tick a task that doesn't build.

## Hard rules
1. **Never change the bundle ID** (`com.soorya.surplus`) or the signing team. That would wipe the user's data container.
2. **Never edit `project.pbxproj` by hand.** Files placed under `Surplus/` are auto-included (synchronized folders). If a target/capability/extension is needed, tell Soorya the exact Xcode clicks.
3. **No third-party packages** unless Soorya approves. Use Apple frameworks + URLSession.
4. **No secrets in code or git.** The Gemini API key lives in the Keychain (`KeychainStore`), entered in Settings.
5. **Never hard-code a Gemini model ID.** Read it from settings (`@AppStorage("geminiModel")`). Your training data contains old IDs such as `gemini-1.5-*` and `gemini-2.5-*`; these are retired or retiring. The default value is whatever Soorya sets. Populate choices via the models list endpoint.
6. **The AI never writes data silently.** AI results go to a review/confirm UI first.
7. **Send the minimum to Gemini**: the food image + food-related text + the compact coach context. No names, no other personal data. (Free-tier inputs may be human-reviewed.)
8. SwiftData model changes: think about migration. Don't rename or remove stored properties casually. If unavoidable, explain the migration and remind Soorya to export a backup first.
9. Don't delete user files, photos or backups in code paths, except the explicit "keep last 5 backups" rotation.

## Tech conventions
- **Swift 6**, strict concurrency. iOS **27** deployment target.
- SwiftUI + `@Observable` classes for state/services; SwiftData `@Model` for persistence; `@Query` in views for lists.
- Networking: `async/await` + `URLSession`; typed `enum` errors; no completion handlers.
- One type per file; files under ~250 lines; folder layout as in `PLAN.md` §0.
- Views stay dumb: formatting/business logic go in services or small helpers that can be tested.
- Day totals are computed from entries, never stored.
- **Design: Monochrome** (PRD §6, approved mockups at https://claude.ai/artifact/LKEhWunfWKo4aR5S8YnU5D, which are reference only, don't copy the HTML).
  - Never hard-code a colour in a view: use `Theme` tokens (`bg #1F1F1F`, `surface #2A2A2A`, `surfaceRaised #333333`, `line #3A3A3A`, `muted #5C5C5C`, `textSecondary #BFBFBF`, `textPrimary #FFFFFF`, `miss #FF5A5F`).
  - Tell data apart by brightness: calories = white, protein = `#BFBFBF`. No other hues. `miss` red appears **only** via `GoalStatusEvaluator` returning `.missed` (PRD §4.7).
  - Numbers/headings in Space Grotesk, body in Inter, via `Typography` helpers.
  - Motion per PRD §6.4: staggered rise-in, ring draw + count-up, spring physics, haptics. Every animation must check `@Environment(\.accessibilityReduceMotion)`.
  - One solid-white primary action per screen.
- Use SF Symbols, `.sensoryFeedback`, `symbolEffect`, Liquid Glass (`.glassEffect`) where it fits the monochrome look.
- Accessibility: Dynamic Type, VoiceOver labels on rings and buttons.
- Tests: Swift Testing (`@Test`) for `GoalCalculator`, `GoalStatusEvaluator`, `PortionUnits`, `NutritionDB` matching, `MealAnalysis` decoding, `BackupService` round-trip.

## Notifications
- **Local notifications only** (`UNUserNotificationCenter`). They need no capability and work on a free Personal Team. **Never add the Push Notifications capability**: Personal Teams can't sign it and the build will fail.
- Every reminder is computed on the phone: supplements, water, meal nudges, the evening gap nudge, the rebuild reminder.
- Use repeating `UNCalendarNotificationTrigger`s; give each a stable identifier (`supp.<id>.<HH:mm>`, `water.<HH>`, `nudge.evening`, `rebuild`) so rescheduling replaces instead of duplicating.
- iOS keeps only the 64 soonest pending local notifications per app: keep the total ≤ ~20.
- Action buttons ("Taken", "Snooze 30 min", "+250 ml") are handled in a `UNUserNotificationCenterDelegate` set up at launch; write to SwiftData from there.
- Don't add the Time Sensitive entitlement unless Soorya asks; if it's tried and signing fails, remove it.

## AI integration notes
- Gemini REST: `POST https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent`, header `x-goog-api-key`. Image as `inline_data` (`image/jpeg`, base64). Use structured output (`responseMimeType: "application/json"` + response schema) so replies decode straight into `MealAnalysis`. Verify field names against the current docs if unsure; don't guess.
- On 429: exponential backoff (max 2 retries), then fall back to `OnDeviceProvider` and show a banner.
- On-device: `import FoundationModels`; check `SystemLanguageModel.default.availability` first; use `@Generable` / `@Guide` structs. Image input is new in iOS 27: **look up the exact attachment API in the SDK** instead of inventing one.
- All prompts live in `Services/AI/Prompts.swift` as constants, so they can be tuned in one place. Follow PRD §5.3 rules.

## Build and check
- Compile check (simulator, no signing):
  `xcodebuild -project Surplus.xcodeproj -scheme Surplus -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build`
  (If that simulator name doesn't exist, run `xcrun simctl list devices available` and pick an iPhone.)
- Tests: same command with `test`.
- The camera doesn't work in the Simulator: use PhotosPicker with images from `tools/sample-photos/`.
- Installing on the real phone is done by Soorya in Xcode (⌘R). Don't try to automate signing.

## Definition of done (per task)
- Builds with zero errors and no new warnings.
- Matches the PRD feature ID(s) it implements (mention them, e.g. "F2, F3").
- Plain-language explanation given; `PROGRESS.md` updated; commit message suggested.
