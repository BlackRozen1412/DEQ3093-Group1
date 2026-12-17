# Release Notes: EduTracker v1.0.0

| Item | Detail |
|---|---|
| Release | v1.0.0 (Product Baseline v1.0.0-prod) |
| CI ID | CI-DOC-001 |
| Release Date | 16/12/2026 |
| Prepared by | Hayatun Syamilah Binti Haidzir Sham, Configuration Manager |
| Based on | v1.0.0-req, v1.0.0-des |

## 1. Features Included

| Feature | Requirement |
|---|---|
| Email and password login | FR-01 |
| Google Sign In | FR-02 |
| Dashboard with upcoming assignments | FR-03 |
| Create, view, search, update and delete assignments | FR-04 to FR-07 |
| Calendar view of due dates | FR-08 |
| Settings page | FR-09 |
| Deadline notifications | FR-10 |
| Logout | FR-11 |

## 2. Package Contents

| Content | Location |
|---|---|
| Source code | lib/, android/, ios/ |
| Package configuration | pubspec.yaml |
| Database script | database/firestore.rules |
| Test cases and results | docs/test/TestCases_v1.0.md |
| Automated unit tests | test/validators_test.dart |
| CI pipeline | .github/workflows/ci.yml |

## 3. QA Test Results

| Item | Result |
|---|---|
| Functional test cases | 12 total: 10 Pass, 1 Fail, 1 N/A |
| Automated unit tests | 6 total: 6 Pass |
| CI pipeline | Passed |

## 4. Known Issues

| Issue | Test Case | Action |
|---|---|---|
| Login rejects valid passwords longer than 8 characters | TC-11 | To be fixed through CR-001 |

## 5. Approval

| Role | Name | Decision |
|---|---|---|
| Project Manager | Hayatun Syamilah Binti Haidzir Sham | Approved for release |
| QA Lead | Nurul Ain Binti Wahidan | Approved |

