# Test Case Document

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| CI ID | CI-TST-001 |
| Version | 1.0 |
| Baseline | v1.0.0-prod |
| Prepared by | Nurul Ain, QA Lead |
| Test Environment | Controlled Library (develop branch), Android Emulator and Android device |
| Date | 15/12/2026 |

## 1. Purpose
This document defines the functional and automated test cases used to verify EduTracker against SRS v1.0. Tests are executed in the Controlled Library (develop branch) before any change is promoted to the Static Library (main branch).

## 2. Functional Test Cases (Manual)

| TC ID | Requirement | Test Scenario | Test Steps | Test Data | Expected Result | Actual Result | Status |
|---|---|---|---|---|---|---|---|
| TC-01 | FR-01 | Login with valid email and 6 character password | Enter email and password, tap Login | student@siswa.upsi.edu.my / abc123 | User is logged in and Dashboard is shown | Logged in successfully | Pass |
| TC-02 | FR-02 | Login with Google account | Tap Sign in with Google, choose account | Valid Google account | User is authenticated and Dashboard is shown | Authenticated successfully | Pass |
| TC-03 | FR-03 | View dashboard | Log in and observe Dashboard | Existing assignments | Upcoming assignments are displayed | Dashboard displayed correctly | Pass |
| TC-04 | FR-04 | Create assignment | Tap Add, fill in form, tap Save | Title: Lab 3, Course: DEQ3093, Due: next week, Priority: High | New assignment appears in list | Assignment added successfully | Pass |
| TC-05 | FR-05 | View and search assignment | Open assignment list, type in search box | Keyword: Lab | Matching assignments are displayed | Assignments displayed correctly | Pass |
| TC-06 | FR-06 | Update assignment | Open assignment, edit due date, tap Save | New due date | Assignment shows updated details | Assignment updated successfully | Pass |
| TC-07 | FR-07 | Delete assignment | Open assignment, tap Delete, confirm | Existing assignment | Assignment is removed from list | Assignment deleted successfully | Pass |
| TC-08 | FR-08 | View calendar | Open Calendar tab, tap a marked date | Date with assignment due | Assignments due on that date are listed | Calendar displayed correctly | Pass |
| TC-09 | FR-09 | Open settings | Open Settings page | n/a | Settings page is displayed | Settings displayed successfully | Pass |
| TC-10 | FR-11 | Logout | Tap Logout | n/a | User returns to Login screen | Logged out successfully | Pass |
| TC-11 | FR-01 | Login with valid password longer than 8 characters | Enter email and password, tap Login | student@siswa.upsi.edu.my / Student@2026 | User is logged in and Dashboard is shown | Error "Invalid password" shown, login blocked | **Fail** (raised as CR-001) |
| TC-12 | FR-12 | Export assignment list to PDF | Tap Export PDF | Existing assignments | PDF file is generated | Feature not available in v1.0 | N/A (pending CR-002) |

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