---
branch: feature/6b27304805c969fadd0d81ac-scroll
base: develop
owner: codex
status: active
scope: "macOS precise trackpad scrolling and adaptive display cadence"
orchestraitor:
  ticket: 6b27304805c969fadd0d81ac
pr:
  url: https://github.com/team-wcv/SwiftTerm/pull/34
  state: open
---

- Changed macOS and Apple terminal views and added fractional scroll tests.
- Verified 738 tests in 64 suites with swift test -j 4 on macOS.
- Remaining checks include physical 60/120 Hz display pacing and iOS CI.
