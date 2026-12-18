# Test Case Document

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| CI ID | CI-TST-001 |
| Version | 1.1 |
| Baseline | v1.1.0 |
| Previous Version | 1.0 (v1.0.0-prod) |
| Change Reference | CR-001, CR-002, CR-003 |
| Prepared by | Nurul Ain Binti Wahidan, QA Lead |
| Test Environment | Controlled Library (develop branch), Android Emulator and Android device |
| Date | 18/12/2026 |

## 1. Purpose
This document records the functional and automated test results used to verify EduTracker against SRS v1.1. It includes regression testing of all v1.0 test cases after CR-001, CR-002 and CR-003 were merged into the Controlled Library (develop branch), and new test cases for the approved changes.

## 2. Functional Test Cases (Manual)

| TC ID | Requirement | Test Scenario | Test Steps | Test Data | Expected Result | v1.0 Status | v1.1 Actual Result | v1.1 Status | CR |
|---|---|---|---|---|---|---|---|---|---|
| TC-01 | FR-01 | Login with valid email and 6 character password | Enter email and password, tap Login | student@siswa.upsi.edu.my / abc123 | User is logged in and Dashboard is shown | Pass | Logged in, Dashboard shown | Pass | Regression |
| TC-02 | FR-02 | Login with Google account | Tap Sign in with Google, choose account | Valid Google account | User is authenticated and Dashboard is shown | Pass | Logged in with Google, Dashboard shown | Pass | Regression, CR-003 |
| TC-03 | FR-03 | View dashboard | Log in and observe Dashboard | Existing tasks | Upcoming tasks are displayed | Pass | Upcoming tasks displayed | Pass | Regression |
| TC-04 | FR-04 | Create task | Tap Add, fill in form, tap Save | Title: Lab 3, Course: DEQ3093, Due: next week, Priority: High | New task appears in list | Pass | Task created and shown in list | Pass | Regression |
| TC-05 | FR-05 | View and search task | Open Tasks tab, type in search box | Keyword: Lab | Matching tasks are displayed | Pass | Matching tasks displayed | Pass | Regression |
| TC-06 | FR-06 | Update task | Open task, edit due date, tap Save | New due date | Task shows updated details | Pass | Due date updated | Pass | Regression |
| TC-07 | FR-07 | Delete task | Open task, tap Delete, confirm | Existing task | Task is removed from list | Pass | Task removed | Pass | Regression |
| TC-08 | FR-08 | View calendar | Open Calendar tab, tap a marked date | Date with task due | Tasks due on that date are listed | Pass | Tasks for selected date listed | Pass | Regression |
| TC-09 | FR-09 | Open settings | Open Settings page | n/a | Settings page is displayed | Pass | Settings page displayed | Pass | Regression |
| TC-10 | FR-11 | Logout | Tap Logout | n/a | User returns to Login screen | Pass | Returned to Login screen | Pass | Regression |
| TC-11 | FR-01 | Login with valid password longer than 8 characters | Enter email and password, tap Login | student@siswa.upsi.edu.my / Student@2026 | User is logged in and Dashboard is shown | Fail | Logged in, Dashboard shown | Pass | CR-001 |
| TC-12 | FR-12 | Export task list to PDF | Open Tasks tab, tap Export PDF icon | Existing tasks | PDF is generated and share sheet opens with title, course name, due date, priority and status | N/A | PDF generated, share sheet opened | Pass | CR-002 |
| TC-13 | FR-12 | Export when user has no tasks | Log in with a new account, open Tasks tab, tap Export PDF icon | Account with no tasks | PDF shows "No tasks found." | New | PDF shows "No tasks found." | Pass | CR-002 |
| TC-14 | FR-12, NFR-02 | PDF only contains the logged in user's tasks | Log in as User A, export PDF, check contents | Two accounts with different tasks | PDF only lists User A's tasks | New | Only User A's tasks listed | Pass | CR-002 |
| TC-15 | NFR-01 | Tasks tab load time after package upgrade | Open Tasks tab 3 times, record time with stopwatch | Existing tasks | Average load time 2 seconds or less, equal or faster than v1.0 | New | Average 0.19 s | Pass | CR-003 |
| TC-16 | FR-01, FR-02 | Email and Google login after package upgrade | Repeat TC-01 and TC-02 on upgraded build | Same as TC-01, TC-02 | Both login methods still work | New | Both login methods work | Pass | CR-003 |

## 3. Automated Unit Tests

Executed automatically by the CI Pipeline (`.github/workflows/ci.yml`) on every Pull Request to develop or main.

| UT ID | Requirement | File | Test | Expected | Status | CR |
|---|---|---|---|---|---|---|
| UT-01 | FR-01 | test/validators_test.dart | Empty email is rejected | "Email is required" | Pass | v1.0 |
| UT-02 | FR-01 | test/validators_test.dart | Invalid email format is rejected | "Invalid email format" | Pass | v1.0 |
| UT-03 | FR-01 | test/validators_test.dart | Valid email is accepted | null (no error) | Pass | v1.0 |
| UT-04 | FR-01 | test/validators_test.dart | Empty password is rejected | "Password is required" | Pass | v1.0 |
| UT-05 | FR-01 | test/validators_test.dart | Password shorter than 6 characters is rejected | "Invalid password" | Pass | v1.0 |
| UT-06 | FR-01 | test/validators_test.dart | 6 character password is accepted | null (no error) | Pass | v1.0 |
| UT-07 | FR-01 | test/validators_test.dart | Password longer than 8 characters is accepted | null (no error) | Pass | CR-001 |
| UT-08 | FR-01 | test/validators_test.dart | 9 character password boundary is accepted | null (no error) | Pass | CR-001 |
| UT-09 | FR-12 | test/pdf_export_service_test.dart | Task is converted into one PDF row with correct columns | Title, Course Name, Due Date, Priority, Status | Pass | CR-002 |
| UT-10 | FR-12 | test/pdf_export_service_test.dart | Missing fields are shown as a dash | "-" for empty fields | Pass | CR-002 |
| UT-11 | FR-12 | test/pdf_export_service_test.dart | ISO date string is formatted correctly | "05/01/2026" | Pass | CR-002 |

## 4. Regression Summary

| Item | Result |
|---|---|
| v1.0 test cases re-executed | TC-01 to TC-10 |
| Regression found | None |
| CR-001 verification | TC-11, UT-07, UT-08 Pass |
| CR-002 verification | TC-12, TC-13, TC-14, UT-09 to UT-11 Pass |
| CR-003 verification | TC-15, TC-16 Pass, UT-01 to UT-11 Pass after upgrade |

## 5. Summary

| Item | v1.0 | v1.1 |
|---|---|---|
| Total functional test cases | 12 | 16 |
| Pass | 10 | 16 |
| Fail | 1 | 0 |
| Not applicable | 1 | 0 |
| Automated unit tests | 6 (6 Pass) | 11 (11 Pass) |

## 6. Revision History

| Version | Date | Description | CR | Author |
|---|---|---|---|---|
| 1.0 | 16/12/2026 | Initial test cases for Product Baseline v1.0.0-prod | N/A | Nurul Ain Binti Wahidan |
| 1.1 | 18/12/2026 | Regression of TC-01 to TC-10, updated TC-11 and TC-12, added TC-13 to TC-16 and UT-07 to UT-11 | CR-001, CR-002, CR-003 | Nurul Ain Binti Wahidan |
