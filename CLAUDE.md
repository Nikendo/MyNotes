# MyNotes — iOS app

iPhone only · portrait only · iOS 17.0+ · Swift 6 (strict concurrency) · SwiftUI · SwiftData · Clean Architecture + MVVM.
Built with the Xcode 26 SDK (required for Liquid Glass). Light mode only.

## Commands

<!-- Replace <Scheme>, <Project> and simulator names with real ones -->
- Build: `xcodebuild -project MyNotes.xcodeproj -scheme MyNotes -destination 'platform=iOS Simulator,name=iPhone 17' build`
- All tests: `xcodebuild test -project MyNotes.xcodeproj -scheme MyNotes -destination 'platform=iOS Simulator,name=iPhone 17'`
- Single target: add `-only-testing:MyNotes`
- Fallback check (iOS 17/18): same `test` with `-destination 'platform=iOS Simulator,name=iPhone 15,OS=17.5'`

After any code change: build + run tests of the affected module. Never report "done" until the build is green.
If UI changed, check the screen in the simulator (screenshot) on iOS 26, and on iOS 17/18 if `#available` branches were touched.

## File headers

Every new Swift file starts with this header:

```swift
//
//  FileName.swift
//  MyNotes
//
//  Created by <Author Name> on <dd.MM.yyyy>.
//
```

- `<Author Name>` is the real name of the developer you are working for, taken from `git config user.name` exactly as written there (don't reorder first/last name).
  If it is not set, ask the developer for their name — never invent one or copy it from other files.
- `<dd.MM.yyyy>` is the file's creation date. The second line is the target name: `MyNotes` or `MyNotesTests`.

Don't change the header (author or date) of existing files.

## Formatting

- Indent Swift code with 4 spaces, no tabs.

## Architecture

Modules and dependency direction (arrow = "depends on"):

```
App (composition root) → PresentationLayer → DomainLayer ← DataLayer
App → DataLayer
```

- **DomainLayer** — pure Swift. Entities (`Sendable` structs), repository protocols, UseCases.
  Must not import: `SwiftUI`, `UIKit`, `SwiftData`, `DataLayer`, `PresentationLayer`.
- **DataLayer** — repository implementations, SwiftData `@Model` classes, networking, `@Model ↔ Entity` mappers.
  `@Model` types never leave DataLayer; only Domain entities are exposed.
- **PresentationLayer** — SwiftUI Views, ViewModels, design system (modifiers, components).
  Depends on DomainLayer only. No `SwiftData`/`DataLayer` imports, no `@Query`.
- **App** — the only place where concrete DataLayer implementations are wired and passed to Presentation.

New feature: Entity + repository protocol + UseCase in Domain → implementation in Data → ViewModel + View in Presentation → wiring in App.

## MVVM

- ViewModel: `@MainActor @Observable final class`. No `ObservableObject`/`@Published`/Combine in new code.
- View owns the VM as `@State private var viewModel: FooViewModel`, initialized via `_viewModel = State(initialValue:)`.
- VM init is cheap and side-effect free; load data in `.task { await viewModel.load() }`.
- VM depends on UseCases (Domain protocols), not on repositories or SwiftData.
- Screen state is an explicit enum (`idle / loading / loaded / failed`), not a set of booleans.
- No business logic in Views; UI formatting lives in the VM or dedicated formatters.

## DI: Environment + constructor injection

- All VM and UseCase dependencies are passed via `init`. No singletons or `static shared`.
- Environment carries dependencies down the view tree: keys declared with `@Entry` in `extension EnvironmentValues`.
  Put protocols/factories (e.g. a UseCase factory) in Environment, never concrete DataLayer classes.
- A View reads a dependency from `@Environment` and passes it to the child screen's VM init.
- Previews and tests use mocks of Domain protocols; previews must not touch the real SwiftData store.

## SwiftData (iOS 17 minimum)

- `ModelContainer` is created once in App and passed to DataLayer; Presentation doesn't know about it.
- `ModelContext` is not `Sendable`: background work goes through `@ModelActor`; return only Sendable entities from it.
- iOS 18+ APIs require `if #available`: `#Unique`, `#Index`, `HistoryDescriptor`, `#Expression`.
- Any `@Model` change = new `VersionedSchema` + a step in `SchemaMigrationPlan`. Never change a model without a migration.
  Schemas live in `DataLayer/Schema`. To change a model: add `NotesSchemaV(N+1)` with a copy of the models, change the copy,
  append it to `NotesMigrationPlan.schemas`, add a `MigrationStage`, point `NotesSchemaCurrent` at it, and add a test
  that opens a store written with the previous version. Shipped versions are frozen: never edit or delete them.
- Create containers only via `NotesStore.makeContainer(_:)` (`.inMemory` for previews/tests), never `ModelContainer(for:)` directly.
- `@Relationship` always with explicit `inverse:` and `deleteRule:`.
- `#Predicate` is limited on iOS 17 (optionals, enums, nested relationships) — cover with a test on iOS 17.
- Tests: `ModelConfiguration(isStoredInMemoryOnly: true)`.

## Swift 6 concurrency

- Strict mode is on (`SWIFT_VERSION = 6.0`, `SWIFT_APPROACHABLE_CONCURRENCY = YES`: nonisolated async functions run on the caller's actor). Fix isolation errors properly.
- Forbidden without explicit approval: `@unchecked Sendable`, `nonisolated(unsafe)`, `@preconcurrency import`, `MainActor.assumeIsolated`.
- async/await instead of callbacks; `Task {}` in a VM only with cancellation (store and cancel it) or via `.task` in the View.

## UI: Liquid Glass and native components

Core rule: **use system components as much as possible** — on iOS 26 they get Liquid Glass automatically; on iOS 17–25 they keep the classic look.

- Use: `NavigationStack`, `TabView`, `.toolbar` + `ToolbarItem`, `.searchable`, `.sheet` with `.presentationDetents`,
  `Menu`, `Picker`, `Toggle`, `Slider`, `List`/`Form`, system button styles, SF Symbols.
- `TabView`: the `Tab` API is iOS 18+ — use `.tabItem` or an `#available` branch.
- Don't break glass on system bars: no `.toolbarBackground(...)`, `.presentationBackground(...)`,
  custom backgrounds behind nav/tab bars, or `UINavigationBarAppearance`/`UITabBarAppearance` with opaque backgrounds.
- Never add `UIDesignRequiresCompatibility` to Info.plist.
- iOS 26-only APIs (`.glassEffect`, `GlassEffectContainer`, `.buttonStyle(.glass/.glassProminent)`, `ToolbarSpacer`,
  `.tabBarMinimizeBehavior`, `.tabViewBottomAccessory`, `.scrollEdgeEffectStyle`) only inside `if #available(iOS 26.0, *)`
  with a sensible fallback (`.regularMaterial`, `.bordered`, `.borderedProminent`).
- Encapsulate these branches in PresentationLayer design-system modifiers (e.g. `.adaptiveGlass()`,
  `.adaptiveGlassButtonStyle()`) instead of scattering `#available` across screens.
- Glass is for the navigation/control layer floating above content. Not for content cards, never glass on glass.
  Group adjacent glass elements in one `GlassEffectContainer`.
- Build a custom component only when no native equivalent exists; propose the native option first.

## Appearance and devices

- Light mode only: `UIUserInterfaceStyle = Light` in Info.plist. Don't add dark color variants,
  but take colors from the Asset Catalog / semantic colors (`.primary`, `.secondary`), never hardcoded RGB in Views.
- iPhone only (`TARGETED_DEVICE_FAMILY = 1`). No iPad-specific code.
- Portrait only: `UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait` (no upside-down, no landscape).
  Don't add landscape layouts, `verticalSizeClass` branches for landscape, or orientation-handling code.
- Layout must work from iPhone SE (3rd gen) to Pro Max, including the largest accessibility text sizes.

## Accessibility (required on every screen)

- Dynamic Type: text styles only (`.body`, `.headline`, …) or `@ScaledMetric`. `.font(.system(size:))` is forbidden.
  At large sizes, re-layout (`ViewThatFits`, `dynamicTypeSize` branches) instead of truncating.
- VoiceOver: icon buttons and images get `accessibilityLabel`; decorative ones `accessibilityHidden(true)`;
  composite cells `accessibilityElement(children: .combine)`; state via `accessibilityValue`/traits.
- Tap targets at least 44×44 pt.
- Respect `accessibilityReduceMotion`, and `accessibilityReduceTransparency` in custom glass/materials
  (native components handle it themselves).
- Never convey meaning by color alone. Text contrast ≥ 4.5:1.
- Screen UI tests include `try app.performAccessibilityAudit()`.

## Localization (L10n) and accessibility keys (A11y)

No string literals for user-facing text or accessibility in Views/ViewModels — use two hand-written enums
in PresentationLayer. No code generators or third-party libraries (SwiftGen, R.swift, etc.).

- **`L10n`** — every user-facing string (titles, buttons, placeholders, alerts, menus, formatted messages).
  Case-less `enum` with nested enums per screen/feature; each key is a `static let` `LocalizedStringResource`
  with a dotted key, an English `defaultValue` and a `comment` for translators:
  ```swift
  enum L10n {
      enum NoteList {
          static let delete = LocalizedStringResource("noteList.delete", defaultValue: "Delete", comment: "Swipe action that deletes a note")
      }
  }
  ```
  Use as `Text(L10n.NoteList.delete)`, `Button(L10n.NoteList.delete) { … }`, `String(localized: L10n.NoteList.delete)`.
  Strings with arguments are `static func` returning `LocalizedStringResource` with interpolation.
- **`A11y`** — everything for accessibility, same nested-per-screen structure:
  - labels, hints and values are `LocalizedStringResource` (translated in `Localizable.xcstrings` like `L10n`),
    e.g. `.accessibilityLabel(Text(A11y.NoteList.addNoteLabel))`;
  - accessibility identifiers are plain `static let` `String` constants used in `.accessibilityIdentifier(_:)`
    and in UI tests (never localized); add the file to the UI test target so tests use the same constants.
- Every new key gets a Russian translation in `Localizable.xcstrings` in the same change; no keys without translation.
- Don't remove or rename existing keys without updating their usages and translations.

## Tests

- New unit tests use Swift Testing (`@Test`, `#expect`, `@Suite`). UI tests use XCTest.
- Domain: UseCase tests with repository mocks. Data: repository tests on in-memory SwiftData.
  Presentation: ViewModel tests (state transitions) with UseCase mocks.

## Never without an explicit request

- Edit `.pbxproj` by hand, change signing, provisioning, entitlements, bundle id.
- Add third-party dependencies (SPM packages).
- Change the SwiftData schema without a migration.
- Commit, push, or switch branches.
