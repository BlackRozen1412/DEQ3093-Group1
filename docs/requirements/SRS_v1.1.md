# Software Requirement Specification (SRS)

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| CI ID | CI-REQ-001 |
| Version | 1.1 |
| Baseline | v1.0.0-req |
| Prepared by | Asyraf, System / Security Architect |
| Approved by | Haya, Project Manager |
| Date | 18 December 2026 |
| Status | Approved |

## 1. Introduction

### 1.1 Purpose
This document defines the approved functional and non functional requirements for EduTracker. It serves as the Requirement Baseline (v1.0.0-req). Any change after this baseline must go through the formal Change Request process.

### 1.2 Scope
EduTracker is a Flutter mobile application that helps university students record, organise and monitor their academic assignments. The system has a single user role: Student. Lecturer interaction, multi user collaboration and AI features are outside the scope of this baseline.

### 1.3 Definitions
| Term | Meaning |
|---|---|
| FR | Functional Requirement |
| NFR | Non Functional Requirement |
| CR | Change Request |
| CCB | Configuration Control Board |
| CRUD | Create, Read, Update, Delete |

## 2. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR-01 | The system shall allow users to log in using a registered email and password. | High |
| FR-02 | The system shall allow users to log in using Google Sign In. | Medium |
| FR-03 | The system shall display a dashboard showing upcoming assignments after login. | High |
| FR-04 | The system shall allow users to create an assignment with title, course name, due date, priority and notes. | High |
| FR-05 | The system shall allow users to view and search all saved assignments. | High |
| FR-06 | The system shall allow users to update existing assignment details and completion status. | High |
| FR-07 | The system shall allow users to delete assignments. | High |
| FR-08 | The system shall display assignment due dates in a calendar view. | Medium |
| FR-09 | The system shall provide a settings page for account and application preferences. | Low |
| FR-10 | The system shall send notifications when an assignment is due soon or overdue. | Medium |
| FR-11 | The system shall allow users to log out and return to the login screen. | High |
| FR-12 | The system shall allow the student to export their own assignment list (tittle, subject, due date, status) into a PDF file that can be saved, printed or shared | Medium |

## 3. Non Functional Requirements

| ID | Category | Requirement |
|---|---|---|
| NFR-01 | Performance | Each screen shall load within 2 seconds on a standard Android device. |
| NFR-02 | Security | Only authenticated users shall access assignment records, and each user shall only see their own data. |
| NFR-03 | Security | Passwords shall be handled by the authentication service and never stored in plain text by the app. |
| NFR-04 | Usability | The interface shall follow Material Design and adapt to different phone screen sizes. |
| NFR-05 | Compatibility | The application shall run on Android devices and the Android Emulator. |
| NFR-06 | Maintainability | Source code shall be version controlled using Git with protected branches and automated checks. |

## 4. Constraints
1. The project must be completed within the semester timeline.
2. The SCM team consists of four members.
3. Only free tier tools and services may be used. 

## 5. Approval

| Role | Name | Decision | Date |
|---|---|---|---|
| Project Manager | Haya | Approved | 9/12/2026 |
| System / Security Architect | Asyraf | Approved | 9/12/2026 |

## Revision History
| Version | Date | Change | CR | Author |
| --- | --- | --- | --- | --- |
| 1.0 | 9 Dec 2026 | Initial Requirement Baseline | N/A | Asyraf |
| 1.1 | 18 Dec 2026 | Added FR-12 Export to PDF | CR-002 | Asyraf |
