# Release Notes: EduTracker v1.1.0

| Item | Detail |
|---|---|
| Release | v1.1.0 |
| CI ID | CI-DOC-001 |
| Version | 1.1 |
| Release Date | 18/12/2026 |
| Prepared by | Hayatun Syamilah Binti Haidzir Sham, Configuration Manager |
| Previous Release | v1.0.0 (v1.0.0-prod) |
| Based on | SRS v1.1, SDD v1.1 |

## 1. Changes in This Release

| CR | Title | Type | Approval | Issue | Status |
|---|---|---|---|---|---|
| CR-001 | Login rejects valid passwords longer than 8 characters | Defect fix (hotfix) | PM | #8 | Released |
| CR-002 | Export assignment list to PDF | New feature (FR-12) | CCB | #9 | Released |
| CR-003 | Upgrade outdated packages to fix slow app response | Environment change (NFR-01) | CCB | #10 | Released |

## 2. Rejected Changes

| CR | Title | Decision | Reason | Issue |
|---|---|---|---|---|
| CR-004 | AI smart scheduling and study suggestions | Rejected by CCB | High cost, privacy risk, outside SRS scope | #[x] (closed as not planned) |

## 3. Features Included

| Feature | Requirement | Status |
|---|---|---|
| Email and password login | FR-01 | Fixed (CR-001) |
| Google Sign In | FR-02 | Unchanged |
| Dashboard with upcoming assignments | FR-03 | Unchanged |
| Create, view, search, update and delete assignments | FR-04 to FR-07 | Unchanged |
| Calendar view of due dates | FR-08 | Unchanged |
| Settings page | FR-09 | Unchanged |
| Deadline notifications | FR-10 | Unchanged |
| Logout | FR-11 | Unchanged |
| Export assignment list to PDF | FR-12 | New (CR-002) |

## 4. Updated Configuration Items

| CI ID | Item | v1.0.0 | v1.1.0 | Changed by |
|---|---|---|---|---|
| CI-REQ-001 | SRS | 1.0 | 1.1 | CR-002 |
| CI-DES-004 | SDD | 1.0 | 1.1 | CR-002 |
| CI-SRC-001 | Login Module | 1.0 | 1.1 | CR-001, CR-003 |
| CI-SRC-002 | Assignment Module | 1.0 | 1.1 | CR-002, CR-003 |
| CI-CFG-002 | pubspec.yaml | 1.0 | 1.1 | CR-002, CR-003 |
| CI-TST-001 | Test Cases | 1.0 | 1.1 | CR-001, CR-002, CR-003 |
| CI-TST-002 | Unit tests | 1.0 | 1.1 | CR-001, CR-002 |
| CI-DOC-001 | Release Notes | 1.0.0 | 1.1.0 | Release |

All other CIs (CI-REQ-002, CI-DES-001 to CI-DES-003, CI-CFG-001, CI-DB-001) remain unchanged from v1.0.0.

## 5. Package Contents

| Content | Location |
|---|---|
| Source code | lib/, android/, ios/ |
| PDF export service (new) | lib/services/pdf_export_service.dart |
| Package configuration | pubspec.yaml, pubspec.lock |
| Database script | database/firestore.rules (unchanged) |
| Requirements | docs/requirements/SRS_v1.1.md |
| Design | docs/design/SDD_v1.1.md |
| Test cases and results | docs/test/TestCases_v1.1.md |
| Automated unit tests | test/validators_test.dart, test/pdf_export_service_test.dart |
| CI pipeline | .github/workflows/ci.yml (unchanged) |
| Change log | CHANGELOG.md |

## 6. QA Test Results

| Item | Result |
|---|---|
| Functional test cases | 16 total: 16 Pass |
| Automated unit tests | 11 total: 11 Pass |
| Regression (TC-01 to TC-10) | No regression found |
| CI pipeline | Passed |

## 7. Known Issues

| Issue | Action |
|---|---|
| None | TC-11 (CR-001) now Pass. TC-12 (CR-002) now implemented and Pass |

## 8. Approval

| Role | Name | Decision |
|---|---|---|
| Project Manager | Hayatun Syamilah Binti Haidzir Sham | Approved for release |
| QA Lead | Nurul Ain Binti Wahidan | Approved |