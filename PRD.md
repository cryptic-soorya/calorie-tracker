# Surplus — Product Requirements (PRD)

> Personal, free, private calorie + supplement tracker for iPhone, built for Indian (and Kerala) food.
> Working name: **Surplus**. Owner: Soorya. Device: iPhone 16 Pro Max. Built on an M4 MacBook Pro.
> Status: planning + visual design finalized (Monochrome), ready for implementation with Claude Code. (14 Dec 2026)

---

## 1. Why this exists

Every decent food tracker is either expensive (subscriptions) or bad at Indian food: it doesn't know what puttu, kadala curry, avial or a "katori" of sambar is, and it ignores the biggest calorie error in Indian cooking: hidden oil and ghee.

Goals:
1. **Free forever**: no subscriptions, no paid developer account, no paid API.
2. **My data stays mine**: stored on the phone, exportable as plain files, no account or server.
3. **Really understands Indian food**: from a photo, and from a chat where I can correct it.
4. **Built for gaining weight, not only losing it**: the coach pushes me to *hit* my quota, not just stay under it.
5. **Beautiful**: feels like a first-party iOS 27 app (Liquid Glass, rings, haptics).

Non-goals (for v1): App Store release, multiple users, social features, a web/PWA version, a backend server.

---

## 2. Primary user

- Me: final-year engineering student, active (badminton + gym), trying to **gain weight/muscle** and finding it hard.
- Takes **creatine** and a **multivitamin (Supradyn)** daily; sometimes whey.
- Eats mostly home-cooked Kerala/South Indian food plus canteen/restaurant food and some packaged stuff.
- Comfortable rebuilding the app from Xcode every 7 days.

---

## 3. Hard constraints (and why)

| Constraint | Consequence for the design |
|---|---|
| **Free Apple ID (Personal Team)** | App expires every **7 days** and must be rebuilt from Xcode. Max 3 sideloaded apps per device, 10 App IDs per 7 days. **No CloudKit/iCloud sync, no push (remote) notifications.** **Local notifications work fully** (scheduled, repeating, with action buttons), and that covers everything Surplus needs because all reminders are generated on the phone. Don't rely on anything after the 7-day expiry: rebuild before it. |
| **Free AI only** | Gemini API **free tier** (Flash / Flash-Lite models) for photo analysis + chat; **Apple's on-device Foundation Model** (iOS 27, supports image input) as the offline/private fallback. |
| **Gemini free-tier terms** | Google may use free-tier inputs to improve products and humans may review them. → Never send anything except the food photo + food-related text. Offer a "Private mode" that uses only the on-device model. |
| **Gemini model IDs change** (Gemini 2.5 was shut down Oct 2026) | Model name is a **setting**, never hard-coded. App can list available models from the API. |
| **Data must survive rebuilds** | Same bundle ID + same team every build → the app's data container is kept. Plus automatic JSON backups to the Files app. **Never delete the app** from the phone. |

---

## 4. Features

Priority: **P0** = MVP (must ship first), **P1** = v1.1, **P2** = nice to have.

### 4.1 Food logging

| ID | Feature | Pri |
|---|---|---|
| F1 | **Snap a meal**: camera or photo library → AI identifies each item, estimates portion (grams + Indian unit), calories, protein, carbs, fat, fiber. | P0 |
| F2 | **Review sheet before saving**: editable list of items (name, portion, macros), each with a confidence badge. Nothing is logged without my confirmation. | P0 |
| F3 | **AI asks when unsure**: if confidence is low, the AI returns clarifying questions as tappable chips ("Sambar or rasam?", "Cooked in coconut oil or ghee?", "How many puttu pieces?"). | P0 |
| F4 | **I can name things**: type "this is kappa and fish curry" or correct an item; it re-estimates. | P0 |
| F5 | **Indian portion units**: katori/bowl, ladle, roti/chapati count, piece, plate, cup, tbsp/tsp, glass, and grams. Each unit maps to grams per food. | P0 |
| F6 | **Hidden fat question**: for curries, fries and sweets, always account for oil/ghee/coconut; quick toggle "light / normal / heavy oil". | P0 |
| F7 | **Manual and text logging**: "2 chapati, dal, 1 egg omelette" → parsed into items. | P0 |
| F8 | **Grounded nutrition**: the AI identifies the food and estimates grams; macros come from a **bundled Indian nutrient database (INDB / IFCT)** when there's a match, and fall back to AI estimates when there isn't. The source is shown per item. | P1 |
| F9 | **Favorites, recents and "usual meals"**: one-tap re-log ("Usual breakfast: 2 puttu + kadala + tea"). | P0 |
| F10 | **Barcode scan** for packaged food via Apple VisionKit + Open Food Facts (free). | P1 |
| F11 | **Copy a meal from yesterday**, edit or delete any entry, move between meals. | P0 |
| F12 | Water tracking: see §4.6 (now P0). | P0 |

### 4.2 Chat coach ("Ask Surplus")

| ID | Feature | Pri |
|---|---|---|
| C1 | Chat screen where I can send text **and photos**. | P0 |
| C2 | The coach knows my **goals, today's totals, recent meals and supplement status** (sent as compact context each turn). | P0 |
| C3 | The coach can **propose actions** (log this meal, edit that item, add water). Actions appear as cards with a Confirm button. It never writes data silently. | P0 |
| C4 | **Gap filler**: "You're 650 kcal and 40 g protein short. Here are 3 options from foods you actually eat." | P0 |
| C5 | Food Q&A: "Is parotta worse than chapati?", "What should I eat after badminton?" | P0 |
| C6 | Weekly review: a short AI summary of averages, consistency, weight trend and one suggestion. | P1 |
| C7 | Chat history stored locally; can be cleared. | P0 |

### 4.3 Goals and progress

| ID | Feature | Pri |
|---|---|---|
| G1 | Onboarding: height, weight, age, sex, activity level, goal mode (**gain** / maintain / lose), pace. | P0 |
| G2 | Auto targets: BMR via Mifflin-St Jeor × activity factor ± surplus/deficit; protein g/kg; fat %; carbs fill the rest. All editable. | P0 |
| G3 | Today dashboard: calorie ring + protein/carbs/fat rings, remaining kcal, meals timeline. | P0 |
| G4 | Weight log + **7-day moving-average trend** (daily scale noise hides real progress). | P0 |
| G5 | Charts: calories and protein per day vs target (7/30/90 days), weight trend, streaks (Swift Charts). | P1 |
| G6 | Adaptive targets: if the weight trend is flat for 2+ weeks in gain mode, suggest +150–200 kcal. | P2 |
| G7 | Apple Health: write weight + dietary energy/protein + water, read active energy (optional; verify Personal Team support). | P2 |
| G8 | **Goal status colours** (rules in §4.7): a pace marker during the day, red only for real misses. | P0 |

### 4.4 Supplements and reminders

| ID | Feature | Pri |
|---|---|---|
| S1 | Supplement list (pre-seeded: Creatine 5 g, Multivitamin, Whey) with dose, unit and schedule (daily times / specific weekdays). | P0 |
| S2 | **Local notifications** with action buttons **"Taken"** / **"Snooze 30 min"**: one tap from the lock screen logs it. | P0 |
| S3 | Today checklist + streaks per supplement. | P0 |
| S4 | Meal reminders (if nothing logged by 2 pm, etc.). | P1 |
| S5 | **Smart evening nudge**: every time a meal is logged, reschedule tonight's 8 pm notification with the *current* gap ("Still 700 kcal short — banana shake?"). | P1 |
| S6 | Water reminders: every 2 h between 9 am and 9 pm, **skipped if I'm already on pace** (rescheduled after each water log). | P1 |
| S7 | Notification rules: local notifications only (see §3); actionable categories; never more than ~20 pending (iOS keeps only the 64 soonest per app). | P0 |

### 4.5 Platform polish

| ID | Feature | Pri |
|---|---|---|
| P1 | **Home-screen and lock-screen widgets**: rings + remaining kcal; interactive "Took creatine" button (App Intents). | P1 |
| P2 | Siri/Shortcuts: "Log creatine", "How many calories left?" (App Intents). | P2 |
| P3 | **Rebuild countdown**: the app reads its own provisioning expiry date, shows "Expires in 2 days" in Settings and schedules a "Rebuild me tonight" notification 24 h before. | P0 |
| P4 | Haptics, SF Symbols animations, dark mode first, Dynamic Type. | P0 |
| P5 | Face ID lock (optional toggle). | P2 |

### 4.6 Water

| ID | Feature | Pri |
|---|---|---|
| W1 | Today card: 12-segment bar (each segment = 250 ml), "1.75 / 3.0 L" readout. | P0 |
| W2 | Quick add **+250 ml** (glass) and **+500 ml** (bottle); undo last entry. | P0 |
| W3 | Custom containers in Settings (e.g. "Gym bottle 750 ml"), shown as extra quick buttons. | P1 |
| W4 | Default target = 35 ml × body weight, + 500 ml on training days, rounded to 0.25 L, minimum 2.5 L; editable. | P0 |
| W5 | Log water from the notification ("+250 ml" action), widget button and Shortcuts. | P1 |
| W6 | Coach knows water status and can propose `addWater`. | P0 |

### 4.7 Goal status rules (how "red" works)

Red is reserved for **real misses**, so it keeps meaning something. Being 800 kcal short at noon isn't a miss: the day isn't over.

| State | When | Look |
|---|---|---|
| On pace | Progress ≥ expected for this time of day | Normal white/grey ring |
| **Behind pace** | > 15 % below the expected amount by now | A small **pace tick** on the ring shows where I should be; label "Behind pace" in white, gentle pulse. No red. |
| **Hit** | Target reached | Ring completes, white check, success haptic (once per day per goal) |
| **Missed** | After **day close** (default 9:30 pm, setting) still below 90 % of target; or a supplement not taken 3 h after its time | Miss red `#FF5A5F` on that goal's number and ring end; the evening nudge says what's left |
| Past days | Progress calendar/charts | Hit = white dot, missed = red dot, no data = hollow |

- Expected amount = target × fraction of the eating window that has passed (window 8 am–10 pm, editable).
- Gain mode: going over calories is fine (no warning up to +15 %). Fat over target is shown neutral, never red.
- Lose mode (if ever used): over target turns red at day close instead.

### 4.8 Data ownership

| ID | Feature | Pri |
|---|---|---|
| D1 | All data in SwiftData on the device. Photos stored compressed (~1024 px JPEG) in the app container. | P0 |
| D2 | **Export**: full JSON backup (+ CSV of food log) via share sheet / Files. | P0 |
| D3 | **Import**: restore from a JSON backup (for a new phone, or after an accidental delete). | P0 |
| D4 | **Auto-backup**: on launch, if the last backup is older than 3 days, write `Surplus-backup-YYYY-MM-DD.json` to the app's Documents folder (visible in Files via `UIFileSharingEnabled`), and keep the last 5. | P1 |
| D5 | Gemini API key stored in the **Keychain**, entered in Settings, never in source code or git. | P0 |

---

## 5. AI behaviour spec

### 5.1 Providers
- **Gemini (default for photos and chat)**: REST `generateContent` with **structured JSON output** (response schema). Model name comes from Settings (default: the current free-tier Flash model; pick from the API's model list).
- **Apple on-device Foundation Model**: used when Private mode is on, when offline, or when Gemini returns 429/quota errors. Uses `@Generable` structs for typed output. Weaker at recognising Indian dishes, so its results are always marked lower confidence.
- Both sit behind one `FoodAIProvider` protocol, so the rest of the app doesn't care which one answered.

### 5.2 Photo analysis output (contract)
```
MealAnalysis {
  items: [ {
    name            // English, e.g. "Puttu"
    localName?      // e.g. "പുട്ട്" / "puttu"
    portionText     // "2 pieces (cylinder)"
    estimatedGrams
    kcal, proteinG, carbsG, fatG, fiberG
    cookingFat      // none | light | normal | heavy
    confidence      // 0–1
    assumptions     // "assumed coconut-oil tempering"
  } ]
  questions: [ { id, text, options[] } ]   // empty if confident
  mealGuess        // breakfast | lunch | snack | dinner
  notes
}
```

### 5.3 Prompt rules (both providers)
- Specialise in **Indian, especially Kerala/South Indian**, home and restaurant food.
- Estimate portions using visible references (plate ~25–27 cm, steel katori ~150 ml, spoon, hand).
- Always consider oil/ghee/coconut/sugar that the photo doesn't show.
- If confidence < 0.6 for any item, or the dish is ambiguous, **ask instead of guessing** (max 3 questions, with options).
- Never invent precision: round kcal to 5, grams to 5.
- Output strictly matches the schema.

### 5.4 Coach context sent per chat turn (kept small)
Goals, today's totals and remaining amounts, the last 3 days' summaries, today's supplement status, favourite foods (top 20 names), current time. **No name, no photos except the one being asked about, no health data beyond these numbers.**

### 5.5 Quota handling
Free tier is roughly single-digit requests per minute: debounce, one request per analysis, exponential backoff on 429, then fall back to on-device with a banner: "Using on-device model (Gemini quota reached)".

---

## 6. Design direction: "Monochrome"

**Reference mockups (approved):** Today + Photo review on the design canvas
https://claude.ai/artifact/LKEhWunfWKo4aR5S8YnU5D. The HTML there is a *visual reference only*; the app is built natively in SwiftUI.

### 6.1 Colour tokens (dark only for v1)

| Token | Hex | Use |
|---|---|---|
| `bg` | `#1F1F1F` | App background; text on white buttons |
| `surface` | `#2A2A2A` | Cards, sheets |
| `surfaceRaised` | `#333333` | Pressed states, photo plate |
| `line` | `#3A3A3A` | Card borders, ring tracks, empty water segments, icon tiles |
| `muted` | `#5C5C5C` | Dashed borders, tertiary bars, disabled |
| `textSecondary` | `#BFBFBF` | Labels, captions, **protein** ring and numbers |
| `textPrimary` / `accent` | `#FFFFFF` | Main text, **calorie** ring, primary buttons, selected chips, filled water |
| `miss` | `#FF5A5F` | **Only** for missed goals (§4.7). The single non-grey colour in the UI. |

Rules: tell things apart by **brightness**, not hue. Only one solid-white action per screen (camera button on Today, "Log" on review). Low-confidence AI badges are inverted (white bg, dark text) so they draw the eye. Food photos stay in full colour.

### 6.2 Type
- Numbers and headings: **Space Grotesk** (bundled .ttf, SemiBold/Bold), tight tracking (-2 %).
- Body: **Inter** (bundled) or SF Pro if bundling is a hassle.
- Sizes: screen title 34, card title 18, big ring number 36, body 15, captions 12 (uppercase + 6 % tracking for section labels).

### 6.3 Shape and layout
- Card radius 18–28, 1 px `line` border, 20 pt screen padding, 14 pt gaps.
- Floating glass tab bar (`.glassEffect` / `.ultraThinMaterial`), 72 pt tall, raised white camera button in the middle.
- Tabs: **Today · Coach · [Camera] · Progress · Stack (supplements)**; Settings from the Today header.

### 6.4 Motion (make it feel expensive, not bouncy)
- Screen entry: cards rise 16 pt and fade in, **staggered ~80 ms**, ease-out (`.spring(response: 0.5, dampingFraction: 0.85)`).
- Rings: draw from 0 on appear (1.2–1.4 s ease-out); the calorie number **counts up** alongside.
- Macro bars: grow from the left (`scaleEffect` anchor `.leading`).
- Camera button: soft white pulse halo every 2.4 s.
- Photo analysis: a glowing scan line sweeps the photo, then item tags pop in one by one (scale 0.6 → 1), then the item list slides up.
- Tap feedback: checkmarks pop (0.4 → 1.15 → 1), totals do a small bump on change, water segments fill with a spring.
- Haptics: `.sensoryFeedback(.success)` on goal hit / "Taken", `.impact(.light)` on steppers and water taps.
- Respect **Reduce Motion**: swap rises/pulses for simple fades.

### 6.5 Tone
- The camera flow should feel instant: shutter → scan line → items slide in.
- Empty states are short and direct ("Nothing logged yet. Breakfast first.").

---

## 7. Success criteria

- Logging a typical home meal takes **< 20 seconds** (photo → confirm).
- Recognises common Kerala dishes (puttu, appam, idiyappam, dosa, idli, sambar, avial, thoran, kadala, fish curry, beef fry, parotta, biryani, kappa) correctly or asks a sensible question.
- Supplement adherence and water logging from the lock screen in **1 tap**.
- Zero data loss across 10 consecutive 7-day rebuild cycles.
- ₹0 spent.

---

## 8. Open decisions (defaults chosen; change any time)

1. **App name**: "Surplus" (default). Bundle ID `com.soorya.surplus`. **Never change the bundle ID after the first install**, or the data container is lost.
2. **Minimum iOS**: iOS 27 (required for on-device image input). If the phone is still on iOS 26, the on-device model can only do text.
3. **Language**: English UI; Malayalam dish names are shown alongside when the AI provides them.
4. **Units**: metric (kg, g, ml).
