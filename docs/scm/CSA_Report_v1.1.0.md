# Configuration Status Accounting Report v1.1.0

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| Report period | v1.0.0-prod to v1.1.0 |
| Prepared by | Hayatun Syamilah Binti Haidzir Sham, Configuration Manager |
| QA input | Nurul Ain Binti Wahidan, QA Lead |
| Date | 19/12/2026 |

## 1. Baseline Summary

| Tag | Type | Content |
|---|---|---|
| v1.0.0-req | Requirement baseline | SRS v1.0, UserReq v1.0 |
| v1.0.0-des | Design baseline | Architecture, ERD, Use Case, SDD v1.0 |
| v1.0.0-prod | Production baseline | Source code, tests, CI pipeline, CI Register, Release Notes v1.0.0 |
| v1.1.0 | Production release | CR-001, CR-002, CR-003 |

## 2. Change Request Status

| CR | Issue | Priority | Submitted | Evaluated | Decision | Implemented | Verified | Closed |
|---|---|---|---|---|---|---|---|---|
| CR-001 | #8 | Critical | 17/12/2026 | 17/12/2026 | Approved (PM), 18/12/2026 | 18/12/2026 | 18/12/2026 | 19/12/2026 |
| CR-002 | #9 | Medium | 17/12/2026 | 17/12/2026 | Approved (CCB), 18/12/2026 | 18/12/2026 | 18/12/2026 | 19/12/2026 |
| CR-003 | #10 | High | 17/12/2026 | 17/12/2026 | Approved (CCB), 18/12/2026 | 18/12/2026 | 18/12/2026 | 19/12/2026 |
| CR-004 | #11 | Low | 17/12/2026 | 17/12/2026 | Rejected (CCB), 18/12/2026 | N/A | N/A | 18/12/2026 (not planned) |

## 3. Traceability Matrix

| CR | Requirement | Design | Code (CI) | Unit Test | Test Case | Branch | PR | Release |
|---|---|---|---|---|---|---|---|---|
| CR-001 | FR-01 | SDD 3.1 Authentication | CI-SRC-001 Login Module (validators.dart) | UT-07, UT-08 | TC-11 | hotfix/CR-001-password-length | #12 | v1.1.0 |
| CR-002 | FR-12 | SDD 3.8 PDF Export | CI-SRC-002 Assignment Module (pdf_export_service.dart, Tasks screen), CI-CFG-002 | UT-09 to UT-11 | TC-12 to TC-14 | feature/CR-002-export-pdf, fix/CR-002-docs-header | #13, #14, #15, #23 | v1.1.0 |
| CR-003 | NFR-01 | N/A | CI-CFG-002 pubspec.yaml, CI-SRC-001, CI-SRC-002 | UT-01 to UT-11 (regression) | TC-15, TC-16 | feature/CR-003-upgrade-packages | #16 | v1.1.0 |
| CR-004 | Out of scope (SRS 1.2) | N/A | N/A | N/A | N/A | N/A | N/A | Rejected |

## 4. Configuration Item Version Changes

| CI ID | Item | v1.0.0-prod | v1.1.0 | Changed by |
|---|---|---|---|---|
| CI-REQ-001 | SRS | 1.0 | 1.1 | CR-002 |
| CI-DES-004 | SDD | 1.0 | 1.1 | CR-002 |
| CI-SRC-001 | Login Module | 1.0 | 1.1 | CR-001, CR-003 |
| CI-SRC-002 | Assignment Module | 1.0 | 1.1 | CR-002, CR-003 |
| CI-CFG-002 | pubspec.yaml | 1.0 | 1.1 | CR-002, CR-003 |
| CI-TST-001 | Test Cases | 1.0 | 1.1 | CR-001, CR-002, CR-003 |
| CI-TST-002 | Unit tests | 1.0 | 1.1 | CR-001, CR-002 |
| CI-DOC-001 | Release Notes | 1.0.0 | 1.1.0 | Release |

Unchanged: CI-REQ-002, CI-DES-001 to CI-DES-003, CI-CFG-001, CI-DB-001.

## 5. Pull Request Log

| PR | Purpose | Author | Base |
|---|---|---|---|
| #12 | CR-001 regression test and fix | Lead Developer | develop |
| #13 | CR-002 PDF export code | Lead Developer | develop |
| #14, #15 | CR-002 SRS v1.1 and SDD v1.1 | System / Security Architect | main (see Section 8) |
| #16 | CR-003 package upgrade | Lead Developer | develop |
| #17, #18 | CHANGELOG (merge conflict simulation) | QA Lead, Lead Developer | develop |
| #19 | Test Case v1.1 | QA Lead | develop |
| #20 | CI Register v1.1 and Release Notes v1.1.0 | QA Lead | develop |
| #21 | Release v1.1.0 | Lead Developer | main |
| #22 | Sync SRS/SDD v1.1 from main into develop | Lead Developer | develop |
| #23 | SRS/SDD v1.1 header fix | Lead Developer | develop |
| #24 | Promote header fix to main | QA Lead | main |

## 6. Pipeline Evidence

| Event | Commit / PR | Result | Link |
|---|---|---|---|
| CR-001 regression test added | 0bcd128 (#12) | Failed (expected) | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50248885937 |
| CR-001 fix pushed | dbba3eb (#12) | Passed | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50249684449 |
| CR-002 PDF export | #13 | Passed | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50265962362 |
| CR-003 package upgrade | #16 | Passed | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50287283241 |
| Release v1.1.0 | #21 | Passed | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50327431665 |
| Header fix promoted to main | #24 | Passed | https://github.com/BlackRozen1412/DEQ3093-Group1/actions/runs/50338681863 |

## 7. Merge Conflict Log

| Branches | File | Cause | Resolved by | Resolution | PR |
|---|---|---|---|---|---|
| feature/changelog-dev vs feature/changelog-qa (merged first via #17) | CHANGELOG.md | Both branches created the same file from the same develop commit with different content (add/add conflict) | Lead Developer | Removed conflict markers and kept both Development and QA entries | #18 |

## 8. Process Deviations

| Event | Impact | Correction | PR |
|---|---|---|---|
| SRS v1.1 (#14) and SDD v1.1 (#15) merged into main instead of develop | main had commits not in develop, release PR blocked as out of date | Sync PR from main into develop | #22 |
| Commit bad74a8 merged develop into main without a PR (Update branch button) | Change entered main outside the review process | Recorded. No code lost, main and develop content verified identical | N/A |
| Release PR #21 merged without an approving review | Release entered main without recorded approval | Later changes (#23, #24) followed full review before tagging | #23, #24 |
| SRS v1.1 and SDD v1.1 headers still showed Version 1.0 | Document identification inconsistent with v1.1.0 | QA review found the issue, fixed in develop and promoted to main before tagging | #23, #24 |

## 9. Release Summary

| Item | Result |
|---|---|
| CRs submitted | 4 |
| CRs approved and released | 3 (CR-001, CR-002, CR-003) |
| CRs rejected | 1 (CR-004) |
| CIs updated | 8 of 14 |
| Functional test cases | 16 Pass |
| Unit tests | 11 Pass |
| Regression | None found |