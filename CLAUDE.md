# __PROJECT_NAME__

## What this is

[One sentence — what the app does and for whom.]

## Stack

- **Platform:** iOS 17+, SwiftUI, SwiftData with CloudKit (private database)
- **Build:** xcodegen — `project.yml` is the source of truth; `.xcodeproj` is generated and gitignored
- **Analytics:** PostHog (`Analytics.shared.capture(_:properties:)`)
- **Monitoring:** Sentry (auto-init in `__PROJECT_PASCAL__App`)
- **Feedback:** in-app FeedbackView → POSTs to Cloudflare worker → creates Linear issue
- **Config:** xcconfig-based secrets in `Config/Secrets.xcconfig` (gitignored)

## Working in this repo

- **Regenerate Xcode project** after editing `project.yml`: `xcodegen generate`
- **Run tests:** `xcodebuild test -scheme __PROJECT_PASCAL__ -destination 'platform=iOS Simulator,name=iPhone 15'`
- **Lint:** `swiftlint` (warns only; not gating)
- **Never commit** `Config/Secrets.xcconfig` — gitignored
- **Never commit** the generated `.xcodeproj` — gitignored

## Spec quartet

- **GOAL.md** — what done looks like + non-goals
- **DESIGN.md** — aesthetic thesis (voice/type/color/motion) + the visual system
- **PLAN.md** — concrete tasks, ordered, with success criteria
- **CLAUDE.md** (this) — the operating manual for working in this repo

## Conventions

- **One SwiftData @Model per file** under `App/Models/`
- **Views** under `App/Views/`, suffixed `View`
- **Services** (singletons or actors) under `App/Services/`
- **No force-unwraps** in production code; tests OK
- **Async/await** over completion handlers; `@MainActor` for UI-touching code
- **Strict concurrency:** the project ships with `SWIFT_STRICT_CONCURRENCY=complete`

## CloudKit notes

- Every `@Model` field needs a default value (CloudKit requirement)
- No `@Attribute(.unique)` — CloudKit doesn't enforce uniqueness
- Relationships must be optional or have defaults
- Test on a real device with iCloud enabled — Simulator CloudKit is flaky

## Distribution

- **TestFlight first:** push builds via Xcode → Organizer → Distribute App
- **App Store:** when retention/quality justifies it; not before
