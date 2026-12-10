# Charles Translator iOS — Project Plan

> **Purpose:** This is the project's living plan. Claude Code's planning mode reads this file and
> updates it. Any session that enters plan mode should start here, treat the relevant sections as
> ground truth, and write its outcomes back into this file rather than scattering plans across
> ad-hoc notes.
>
> **Status:** v1 feature-complete and in TestFlight (latest: 1.0 (4), 2026-12-11). An external
> (speech-service) decision remains open.

---

## Project snapshot

A native iOS port of the [Charles Translator Android app](https://github.com/ufal/charles-translator-android)
(`cz.cuni.mff.ufal.translator.ios`), translating via UFAL MFF UK's [LINDAT/CLARIAH-CZ](https://lindat.mff.cuni.cz).

- **Stack:** SwiftUI + SwiftData, Swift 6 (strict concurrency), iOS 26.0 deployment target, Xcode 27.0.
- **Features:** Translate, Conversation, History, Settings (privacy consent, offline speech-model
  availability, About), onboarding consent sheet.
- **Languages (6):** cs, en, fr, pl, ru, uk.
- **Translation:** `LiveTranslationAPIClient` (LINDAT API, HTTPS only — `ITSAppUsesNonExemptEncryption = false`).
- **Voice in/out:** Apple `SFSpeechRecognizer` (dictation) + `AVSpeechSynthesisVoice` (speech),
  behind the `SpeechRecognitionService` / `TextToSpeechService` protocols.
- **Localization:** fully localized en, cs, uk, ru, sk via `Resources/Localizable.xcstrings`.
  See `Documentation/LocalizationNotes.md` for human-review items.

### Current state (verified)

- Working tree is clean; everything on `main` is committed and pushed.
- **Universal app already:** `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone + iPad), all four orientations
  on iPad. The iPad UI is currently the iPhone layout stretched — see "Native iPad + iOS UI refresh" below.

### Distribution / TestFlight (verified 2026-12-10)

App Store Connect one-time setup is **done**: Apple Distribution certificate (team `8YW3ZU8MFU`,
expires 2027-09-15) in the keychain, app registered (Apple ID `6799225739`), signing automatic.

| Build | Uploaded | Contents | How |
|-------|----------|----------|-----|
| 1.0 (1) | 2026-09-15 | up to `67611b9` (before offline-model indicators) | Xcode Organizer |
| 1.0 (2) | 2026-09-15 | same archive as (1), re-uploaded | Xcode Organizer |
| 1.0 (3) | 2026-12-10 | `13b86b4` — first build with offline-speech-model indicators | `Scripts/testflight.sh 3` → Organizer upload |
| 1.0 (4) | 2026-12-11 | `2b78dc9` — native iPad/iOS UI refresh, iPhone Duo toolbar placement, iPhone landscape, sentence-spacing fix | `Scripts/testflight.sh 4` → Organizer upload |

- **Next build number: 5.** Build numbers must strictly increase per marketing version `1.0`.
- No App Store Connect API key is configured, so `Scripts/testflight.sh <n>` archives + exports and
  the upload is done by hand: Xcode › Window › Organizer › Archives › select build › Distribute App ›
  App Store Connect (or *TestFlight Internal Only* to make the build un-submittable to the App Store).
  Copy `build/CharlesTranslator.xcarchive` into `~/Library/Developer/Xcode/Archives/<date>/` for it
  to appear in Organizer. Setting `ASC_KEY_ID`/`ASC_ISSUER_ID` (+ `.p8` key) would let the script
  upload directly.
- Uploading does **not** release to the App Store; that needs an App Store version + App Review
  submission, which has not been done. Intent for now: **TestFlight only**.
- An App Store submission of this universal app will require **iPad screenshots** (the current
  provisional ones in `Documentation/screenshots for AppStore/` are iPhone).

---

## Roadmap

### ✅ Done — v1 core
- Native iOS scaffold (translation, conversation, history, settings, consent).
- Swift 6 / actor-isolation, AVAudioSession threading, audio-format crash, shared-speech-service
  fixes, keyboard dismiss, full iPad orientation support, in-memory SwiftData fallback.
- On-device speech-model availability surfaced in Settings + a blue on-device dot on the mic
  (see plan below).
- TestFlight tooling, privacy manifest, export compliance, app icon, provisional App Store screenshots.
- App Store Connect setup + TestFlight builds 1–4 (see "Distribution / TestFlight" above).
- Localization review notes (see `Documentation/LocalizationNotes.md`).

### 📋 Completed implementation plan — Offline-model indicators & mic on-device styling
*Source: plan-mode file `golden-waddling-river.md`; implemented in commit `0d91fd8`.*

The app forces on-device recognition when the locale supports it but gave the user no way to see
which languages work offline, and the mic button was hidden for languages where the recognizer was
momentarily unavailable. Two changes:

1. **Settings "Offline speech models" section** — lists all 6 languages with per-language indicators
   for whether the **dictation** (recognition) model and the **speech** (synthesis) model are
   downloaded for on-device/offline use (filled blue = on-device, gray = online-only/unavailable).
2. **Mic button always shown** when Apple supports the source language (even server-only), with a
   small **blue corner dot** when that language's dictation model is on-device.

Key implementation notes:
- `SFSpeechRecognizer` is used for dictation; `AVSpeechSynthesisVoice` for speech. There is **no true
  public "is Downloaded" flag on iOS** — presence of a `.premium`/`.enhanced` voice for the locale is
  the standard proxy for an offline-capable voice. Documented, not a bug.
- Done: `SpeechRecognitionService.supportsRecognition(/supportsOnDeviceRecognition)`,
  `TextToSpeechService.hasVoice(/supportsOnDeviceVoice)`, `OfflineSpeechStatusStore`,
  `SettingsView` section, `MicButton` corner dot, `Color.charlesBlue`.

### 🔜 Future work (documented, not yet implemented)

#### Native iPad + iOS UI refresh (next candidate)
*Goal: the most native, modern feel on both iPhone and iPad — usability first. Checked against the
HIG (Materials/Liquid Glass, Color, Windows, Multitasking, Split views) and SwiftUI docs for the
iOS/iPadOS 26 deployment target + Xcode 27 SDK, 2026-12-10.*

The app already ships universal (`TARGETED_DEVICE_FAMILY = "1,2"`, all iPad orientations, no
`UIRequiresFullScreen`). Today the iPad shows the iPhone layout stretched.

**Platform facts that shape the design**
- **iPadOS 26 windowing:** in "Windowed" mode people freely resize windows (Mac-like, with window
  controls at the *leading edge of the toolbar*). Layout must therefore adapt to *window width*
  (size class / available width), never to device idiom — an iPad window can be phone-narrow.
  HIG: don't put toolbar buttons at the leading edge where window controls would cover them.
- **Liquid Glass:** standard bars, tab bars, toolbars, sheets and system button styles adopt it
  automatically. HIG: glass is for the *functional layer* (navigation/controls) only — **never in the
  content layer**; use custom glass sparingly; tint (stained glass) only the primary action; don't
  colour multiple controls. iOS 27 refreshed materials/bars come for free with standard components.
- **Tab bar vs sidebar:** with `TabView` on iPadOS 18+ the tab bar already floats at the top;
  `.tabViewStyle(.sidebarAdaptable)` lets it morph into a sidebar. Apple's advice: start with a tab
  bar if unsure — with 4 peer destinations, the tab bar is right; sidebar is optional.
- **Menu bar on iPad (iPadOS 26):** SwiftUI `.commands { CommandMenu … }` populates it, and every
  item with `.keyboardShortcut` also becomes a hardware-keyboard command.
- **Multiple windows:** not enabled (no `UIApplicationSupportsMultipleScenes`). Keep it that way for
  now: `AppEnvironment` (view models, speech services) is app-scoped, so a second window would mirror
  the same state and fight over the mic/audio session. Revisit only if per-window state is wanted.
- **iOS 27-only APIs** (`visibilityPriority`, `toolbarOverflowMenu`, `topBarPinnedTrailing`, swipe
  actions on any view) need `#available(iOS 27, *)`. **Decision (2026-12-10): keep the iOS 26
  deployment target**; use iOS 27 APIs only behind `#available` with an iOS 26 fallback.

**Status (2026-12-10): first pass implemented** — steps 1–7 below are in the app, verified on the
iPad Pro 13" simulator (portrait, landscape with sidebar, keyboard) and iPhone 17; 22 unit tests
pass. Remaining: step 8's full checklist (Stage Manager live-resizing, Dynamic Type, Reduce
Transparency / Increase Contrast, real devices), iPad App Store screenshots, and small polish —
large navigation titles don't align with the centred readable column in wide windows.

Implementation notes:
- `DesignSystem/ReadableWidth.swift` — `readableContentMargins()`; on iPad the scroll view runs
  under the sidebar (reported as a leading safe-area inset) and content margins are measured from
  its full edge, so the sidebar width is added to the leading margin.
- Language selection is now a native `Menu` + inline `Picker` (`LanguageMenu`), replacing the
  modal picker sheet; the Translate controls live in a `.safeAreaBar(edge: .bottom)`
  `GlassEffectContainer`, so they ride above the keyboard.
- `App/TranslatorCommands.swift` — iPad menu bar: Translate menu (⇧⌘S swap, ⇧⌘D dictation,
  ⇧⌘C copy, ⇧⌘R speak, ⇧⌘K clear conversation) and ⌘1–⌘4 for the tabs.
- Fixed on the way (pre-existing): translated sentences were concatenated without spaces and kept
  the backend's trailing newline (`TranslationResult.joinedText`).

**iPhone Duo (foldable, iOS 27.1) — checked 2026-12-10 on the "iPhone Duo" simulator (outer display):**
- The system moves tab bars and *system* toolbars to a vertical rail on the trailing (right) edge on
  the outer display and on the inner display in landscape (HIG: "Designing for iPhone Duo").
  Our tab bar does this correctly.
- Our custom Translate/Conversation control bar (`safeAreaBar` + `GlassEffectContainer`) is **not**
  a system toolbar, so it stays at the bottom — against the HIG ("don't override the default bar
  placement"; the outer display is short, so vertical space matters most there).
- **Fixed (2026-12-11):** Translate's mic and swap are now system toolbar items
  (`ToolbarItemGroup(placement: .topBarTrailing)`): top right on iPhone, beside the top tab bar
  on iPad, and on the vertical rail on iPhone Duo — verified on all three simulators. A
  `.bottomBar` toolbar was tried first but sits behind the tab bar on iPhone. The language menus
  moved into the content as headers of the input/output panes. On iOS 27.1+
  `toolbarVerticalCompressionBehavior(.prefersToolbarItems)` keeps them over the tab bar when the
  rail is cramped.
- **iPhone landscape enabled (2026-12-11):** the iPhone had been portrait-only since the scaffold
  (no recorded reason); it now supports portrait + both landscapes. Upside-down portrait stays off
  on iPhone — iOS ignores it on Face ID / Dynamic Island iPhones anyway. Translate uses the
  side-by-side layout whenever width is regular *or* height is compact (iPhone landscape).
  Verified on iPhone 17 and 17 Pro Max. Known tight spot: iPhone 17 landscape with the keyboard
  up leaves a ~2-line editor and the floating keyboard "Done" button covers the end of the first
  translation line — inherent to a 402 pt-tall screen; revisit if testers complain.
- Conversation keeps its in-content mic row on purpose: the two mics map to the left/right sides
  of the conversation (HIG: keep controls near the content they affect).
- Inner (unfolded) display not yet tested: unfolding needs Xcode's Device Hub (no `simctl`
  command). The Translate side-by-side split already sits on the fold line; on iOS 27 consider
  `ArrangementView` (split style) so the panes adapt when the device is partially folded, and check
  the `.division` `ReservedRegion` for the hinge.

**Planned changes**
1. **Navigation (both):** migrate `.tabItem` to the `Tab(_:systemImage:value:)` API; add
   `.tabViewStyle(.sidebarAdaptable)` (iPad: top tab bar ⇄ sidebar; iPhone unchanged bottom bar);
   `.tabBarMinimizeBehavior(.onScrollDown)` on iPhone for content-heavy screens (History).
2. **Accent colour:** make Charles red the asset-catalog `AccentColor` instead of per-view
   `foregroundStyle(Color.charlesRed)`, so system controls, selection and prominent glass pick it up.
3. **Controls into the glass layer, out of the content layer:**
   - Translate: move the language pills + swap into the navigation bar / toolbar (system glass),
     replacing the custom `.thinMaterial` capsules; the mic stays a primary action —
     `.buttonStyle(.glassProminent)` tinted red while listening (the one tinted control).
   - Conversation: put the two mics + language menu in a bottom toolbar (system glass) instead of a
     hand-built row.
   - Remove custom backgrounds/`.plain` styling on controls where a system style fits.
4. **Translate layout (regular width):** input and translation side by side under the language bar;
   larger output type; stacked in compact width (iPhone, narrow iPad windows).
5. **Readable widths:** cap conversation bubbles, History rows and Settings to a readable width on
   wide windows; Settings stays a standard `Form`.
6. **Menu bar + keyboard:** `CommandMenu("Translate")` with Translate (⌘↩), Swap languages,
   Start/stop dictation, Copy translation, Speak translation; Clear conversation; ⌘1–4 tab switching
   if not provided by the system.
7. **Pointer & polish:** hover effects on custom controls, `.contextMenu` on history rows/bubbles
   (Copy, Speak, Favourite), drag-out of translated text.
8. **Verify:** compact ↔ regular transitions while live-resizing a window, Stage Manager/windowed
   mode, both orientations, Dynamic Type, Reduce Transparency / Increase Contrast; iPad screenshots
   for App Store Connect.

#### Speech output / speech-to-speech seed
A speech-output (speaker) control that reads the translated text aloud via `TextToSpeechService`.
- Default off — tap to read the current output once.
- Optional always-on mode (e.g. long-press/double-tap on the speaker icon) that auto-reads each new
  translation immediately.
- Guarded by `supportsOnDeviceVoice(for:)` / `hasVoice(for:)` — the capabilities surfaced by the
  Settings section added above.

#### Full offline translation
Downloadable translation models (per the backend's future offering) enabling Translate and
Conversation fully offline, complementing the on-device dictation/synthesis models.
- Needs a model download/store mechanism and offline inference.
- The Settings "Offline speech models" section is the natural home for the language-coverage UI.
- **Major milestone, out of scope now.**

---

## Open decision — UWebASR voice recognition (in progress)

Full research and live-prototype findings: [`Documentation/UWebASR-Research.md`](UWebASR-Research.md).

**The ask:** optionally switch voice input to [UWebASR](https://uwebasr.zcu.cz/) (Pilsen group),
selectively for supported languages, gated by a Settings "Voice recognition system" toggle
(mirroring Android's `Google` vs `Charles University`). **Net-new integration** — the Android app
actually uses *cunispeech*, a different engine with no existing iOS/Android UWebASR client.

**Findings (verified):**
- Languages: UWebASR covers **cs/en/pl** of our six; fr/ru/uk are not offered → clean gating table.
- **Batch POST** works (16 kHz mono Ogg/Opus) and returns exact transcripts, but shows **no live
  partials** during upload — a regression vs Apple's `SFSpeechRecognizer`.
- `Transfer-Encoding: chunked` POST is **hard-blocked** (HTTP 400) by their nginx proxy.
- The only genuine live-streaming path, **`GET ?url=<public-audio>&stream=1`**, streams partials but
  requires a **publicly reachable audio URL** (server pulls), i.e. a relay we don't own — plus it's
  flaky under load (503 `WORKER_SEND_FAILED`).

**Assessment (user's):** Apple ASR currently gives a better service than a batch-POST UWebASR build.
UWebASR is only worth adopting if the **live-streaming option** (`GET stream=1`) can work for a
device mic.

**Status: BLOCKED on an external decision.** The user is discussing enabling live streaming with the
service owners. **No implementation is performed until that resolves.**

**If the decision lands:**
1. Add a Settings "Voice recognition system" toggle (Apple vs UWebASR), defaulting to Apple.
2. Gate UWebASR to cs/en/pl; fall back to Apple for fr/ru/uk (and for unsupported pairs).
3. Resolve relay architecture for live streaming (the open engineering question).

---

## How to work on this project

- Read `Documentation/project-plan.md` before planning or starting significant work. Update it when
  a phase completes or the roadmap changes.
- Keep the plan in this file rather than one-off markdown notes, so it is discoverable across sessions.
- See `CLAUDE.md` at the repo root for build/test commands, distribution, and localization workflow.