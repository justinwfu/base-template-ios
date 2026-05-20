# base-template-ios

iOS app base template for `/mili:scaffold`. SwiftUI + SwiftData + CloudKit, with PostHog, Sentry, and a feedback pipeline pre-wired.

## What's in the box

- **xcodegen** project (`project.yml`) — generates `.xcodeproj` on demand, no pbxproj churn
- **SwiftUI app** with TabView root, Settings screen, About screen
- **SwiftData + CloudKit** model container with private-database sync
- **PostHog** analytics (`Analytics.shared.capture(_:)`)
- **Sentry** crash + error monitoring
- **FeedbackService** — in-app feedback view that POSTs to a configurable Cloudflare worker (worker lives in a separate repo)
- **xcconfig-based secrets** — gitignored, populated per-install
- **GitHub Actions CI** — `xcodebuild test` on PRs
- **Spec quartet** — CLAUDE.md, GOAL.md, PLAN.md, DESIGN.md

## Scaffolding from this template

Use `/mili:scaffold <name> --ios` (once the scaffold skill knows about iOS), or manually:

```bash
NAME=dbt-card                     # your kebab-case repo/bundle name
PASCAL=DbtCard                    # PascalCase equivalent — Swift type/module name

gh repo create "$NAME" --template justinwfu/base-template-ios --private --clone
cd "$NAME"

# Replace placeholders in file contents (-print0 + xargs -0 handles spaces in Preview Content/)
find . -type f -not -path './.git/*' -print0 \
  | xargs -0 sed -i '' "s/__PROJECT_PASCAL__/$PASCAL/g; s/__PROJECT_NAME__/$NAME/g"

# Rename files (PASCAL placeholder only — those are Swift type-named)
find . -type f -name '*__PROJECT_PASCAL__*' -print0 \
  | while IFS= read -r -d '' f; do mv "$f" "${f//__PROJECT_PASCAL__/$PASCAL}"; done

cp Config/Secrets.xcconfig.example Config/Secrets.xcconfig
xcodegen generate
open "$PASCAL.xcodeproj"
```

### Placeholder convention

| Placeholder | Form | Used for |
|-------------|------|----------|
| `__PROJECT_NAME__` | `dbt-card` (kebab) | Bundle ID, CloudKit container, GitHub repo URL, feedback `app` field |
| `__PROJECT_PASCAL__` | `DbtCard` (PascalCase) | Swift module/type names, `.xcodeproj` name, scheme name, file names |

Why two: Swift identifiers can't contain hyphens, but bundle IDs and repo names are kebab by convention.

## Per-install setup

After scaffolding, you'll need to:

1. **Apple Developer:** sign in via Xcode → Signing & Capabilities, pick your team
2. **CloudKit container:** Xcode auto-creates `iCloud.com.justinfu.<name>` on first build; verify in [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard/)
3. **PostHog:** create a project at posthog.com, copy the project API key into `Config/Secrets.xcconfig` → `POSTHOG_API_KEY`
4. **Sentry:** create a project at sentry.io, copy the DSN into `Config/Secrets.xcconfig` → `SENTRY_DSN`
5. **Feedback worker:** deploy `justinwfu/feedback-worker` (or point at an existing instance), copy the URL + per-app API key into `Config/Secrets.xcconfig`

## Dependencies

Requires on the dev machine:
- Xcode 15+ (iOS 17 SDK)
- `xcodegen` (`brew install xcodegen`)
- `swiftlint` (`brew install swiftlint`) — optional but recommended

## Why xcodegen

`.xcodeproj/project.pbxproj` is a textually hostile file format. xcodegen lets the project be described declaratively in `project.yml`; the `.xcodeproj` is generated and gitignored. Eliminates merge conflicts on the project file and makes templating tractable.
