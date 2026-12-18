# Changelog

## [1.1.0] - 19/12/2026
### Changed (Development)
- CR-001: Removed 8 character password limit (hotfix)
- CR-002: Added PDF export for task list (FR-12)
- CR-003: Upgraded outdated dependencies (NFR-01)

### Verified (QA)
- CR-001: TC-11 now Pass, regression UT-07 and UT-08 added
- CR-002: TC-12 to TC-14 Pass
- CR-003: TC-15 and TC-16 Pass, no regression in TC-01 to TC-10

### Rejected
- CR-004: AI smart scheduling rejected by CCB (cost, privacy risk, outside SRS scope)

## [1.0.0] - 16/12/2026
### Baseline
- Initial production baseline v1.0.0-prod (FR-01 to FR-11)
- Known issue: TC-11 login fails for passwords longer than 8 characters (fixed in 1.1.0 through CR-001)
