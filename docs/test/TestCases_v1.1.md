# Test Case Document

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| CI ID | CI-TST-001 |
| Version | 1.1 |
| Baseline | v1.1.0-prod |
| Prepared by | Nurul Ain, QA Lead |
| Test Environment | Controlled Library (develop branch), Android Emulator and Android device |
| Date | 18/12/2026 |

## 1. Purpose
This document defines the functional and automated test cases used to verify EduTracker against SRS v1.0. Tests are executed in the Controlled Library (develop branch) before any change is promoted to the Static Library (main branch).

## 2. Functional Test Cases (Manual)

| TC ID | Requirement | Description | Expected Result | v1.0 Result | v1.1 Result | CR |
|---|---|---|---|---|---|---|
| TC-01 | FR-01 | Login with valid email and 6 character password | Enter email and password, tap Login | student@siswa.upsi.edu.my / abc123 | User is logged in and Dashboard is shown | Logged in successfully | Pass | Pass | N/A
| TC-02 | FR-02 | Login with Google account | Tap Sign in with Google, choose account | Valid Google account | User is authenticated and Dashboard is shown | Authenticated successfully | Pass | Pass | N/A
| TC-03 | FR-03 | View dashboard | Log in and observe Dashboard | Existing assignments | Upcoming assignments are displayed | Dashboard displayed correctly | Pass | Pass | N/A
| TC-04 | FR-04 | Create assignment | Tap Add, fill in form, tap Save | Title: Lab 3, Course: DEQ3093, Due: next week, Priority: High | New assignment appears in list | Assignment added successfully | Pass | Pass | N/A
| TC-05 | FR-05 | View and search assignment | Open assignment list, type in search box | Keyword: Lab | Matching assignments are displayed | Assignments displayed correctly | Pass | Pass | N/A
| TC-06 | FR-06 | Update assignment | Open assignment, edit due date, tap Save | New due date | Assignment shows updated details | Assignment updated successfully | Pass | Pass | N/A
| TC-07 | FR-07 | Delete assignment | Open assignment, tap Delete, confirm | Existing assignment | Assignment is removed from list | Assignment deleted successfully | Pass | Pass | N/A
| TC-08 | FR-08 | View calendar | Open Calendar tab, tap a marked date | Date with assignment due | Assignments due on that date are listed | Calendar displayed correctly | Pass | Pass | N/A
| TC-09 | FR-09 | Open settings | Open Settings page | n/a | Settings page is displayed | Settings displayed successfully | Pass | Pass | N/A
| TC-10 | FR-11 | Logout | Tap Logout | n/a | User returns to Login screen | Logged out successfully | Pass | Pass | N/A
| TC-11 | FR-01 | Login with valid password longer than 8 characters (Student@2026) | Login successful | Fail | Pass | CR-001 |
| TC-12 | FR-12 | Export assignment list to PDF from Assignment List screen | PDF generated and share sheet opens | N/A | Pass | CR-002 |
| TC-13 | FR-12 | Export when user has no assignments | PDF shows "No assignments found." | N/A | Pass | CR-002 |
| TC-14 | FR-12 | PDF only contains logged in user's assignments | No data from other users | N/A | Pass | CR-002 |
| TC-15 | NFR-01 | Assignment list loads after package upgrade | Load time equal or faster than v1.0 | N/A | Pass | CR-003 |
| TC-16 | FR-01 | Google Sign In still works after package upgrade | Login successful | N/A | Pass | CR-003 |

## 3. Automated Unit Tests

Executed automatically by the CI Pipeline (`.github/workflows/ci.yml`) on every Pull Request to develop or main.

| UT ID | Requirement | File | Test | Expected | Status |
|---|---|---|---|---|---|
| UT-01 | FR-01 | test/validators_test.dart | Empty email is rejected | "Email is required" | Pass |
| UT-02 | FR-01 | test/validators_test.dart | Invalid email format is rejected | "Invalid email format" | Pass |
| UT-03 | FR-01 | test/validators_test.dart | Valid email is accepted | null (no error) | Pass |
| UT-04 | FR-01 | test/validators_test.dart | Empty password is rejected | "Password is required" | Pass |
| UT-05 | FR-01 | test/validators_test.dart | Password shorter than 6 characters is rejected | "Invalid password" | Pass |
| UT-06 | FR-01 | test/validators_test.dart | 6 character password is accepted | null (no error) | Pass |

## 4. Summary

| Item | Count |
|---|---|
| Total functional test cases | 12 |
| Pass | 10 |
| Fail | 1 (TC-11, raised as CR-001) |
| Not applicable | 1 (TC-12, pending CR-002) |
| Automated unit tests | 6 (all Pass) |

## Unit Test Summary
| UT ID | Description | Result | CR |
|---|---|---|---|
| UT-01 to UT-06 | Baseline email and password validation | Pass | N/A |
| UT-07 | Password longer than 8 characters accepted | Pass | CR-001 |
| UT-08 | 9 character boundary accepted | Pass | CR-001 |
| UT-09 | PDF row mapping | Pass | CR-002 |
| UT-10 | Missing field shows dash | Pass | CR-002 |
| UT-11 | Date formatting | Pass | CR-002 |

## Regression Summary
All TC-01 to TC-10 re-executed on develop after CR-001, CR-002 and CR-003 merges. No regression found.