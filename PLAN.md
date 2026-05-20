# __PROJECT_NAME__ — Plan

Concrete, ordered, agent-executable tasks. Each task has a success check.

## Phase 0: Bootstrap (one-time)

- [ ] Sign in to Apple Developer team in Xcode, set DEVELOPMENT_TEAM in Secrets.xcconfig
- [ ] Create PostHog project, set POSTHOG_API_KEY in Secrets.xcconfig
- [ ] Create Sentry project, set SENTRY_DSN in Secrets.xcconfig
- [ ] Deploy or point at feedback worker, set FEEDBACK_WORKER_URL + FEEDBACK_API_KEY
- [ ] Verify first build runs on simulator: `xcodebuild -scheme __PROJECT_PASCAL__ -destination 'platform=iOS Simulator,name=iPhone 15' build`
- [ ] Verify first build runs on device with iCloud sync

## Phase 1: [First user-facing milestone]

- [ ] [Concrete task with success check]
- [ ] [Concrete task with success check]

## Phase 2: [Next milestone]

- [ ] ...

## Appendix: Deferred ideas

- [Things explicitly punted to v2]
