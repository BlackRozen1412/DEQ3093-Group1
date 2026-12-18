# Software Design Document (SDD)

| Item | Detail |
|---|---|
| Project | EduTracker: Student Assignment Tracking Mobile Application |
| CI ID | CI-DES-004 |
| Version | 1.1 |
| Baseline | v1.1.0 |
| Prepared by | asyraf, System / Security Architect |
| Approved by | haya, Project Manager |
| Date | 18 December 2026 |
| Status | Approved |
| Related Documents | SRS v1.1 (CI-REQ-001), Architecture Diagram (CI-DES-001), ERD (CI-DES-002), Use Case Diagram (CI-DES-003) |

## 1. Introduction

### 1.1 Purpose
This document describes how EduTracker is designed to meet the requirements in SRS v1.1. It forms part of the Design Baseline (v1.1.0), including Section 3.8 added under CR-002. Any design change after this baseline must go through the formal Change Request process.

### 1.2 Scope
EduTracker is a Flutter mobile application for Android that allows a single student user to manage academic assignments through authentication, a dashboard, assignment CRUD, a calendar view, settings, deadline notifications and logout.

## 2. Architectural Design

EduTracker uses a four layer architecture. Each layer has one responsibility, which keeps the code organised and makes future changes easier to control.

![System Architecture](Architecture_v1.0.png)

| Layer | Responsibility | Main Components |
|---|---|---|
| Presentation Layer | Displays screens and receives user input | Login, Dashboard, Assignment List, Add/Edit Form, Calendar, Settings screens |
| Application Logic Layer | Validates input, controls navigation and coordinates CRUD and reminders | Validators, navigation routes, reminder scheduler |
| State Management Layer | Refreshes the UI automatically when data changes | State listeners / providers |
| Data Storage Layer | Reads and writes user and assignment records | Data service connected to Cloud Firestore |

### 2.1 External Services

| Service | Purpose |
|---|---|
| Firebase Authentication | Email and password login (FR-01) |
| Google Sign In | Google account login (FR-02) |
| Cloud Firestore | Stores user and assignment data |
| Local Notification Service | Shows deadline reminders on the device (FR-10) |

## 3. Module Design

### 3.1 Authentication Module
**Related requirements:** FR-01, FR-02, NFR-02, NFR-03
**Related CI:** CI-SRC-001

| Item | Design |
|---|---|
| Input | Email and password, or Google account selection |
| Validation | `Validators.email()` checks the email format. `Validators.password()` checks that the password is not empty and meets the minimum length of 6 characters |
| Process | Valid credentials are sent to Firebase Authentication. Google login uses Google Sign In, then signs in to Firebase with the returned credential |
| Output | Success: navigate to Dashboard. Failure: show an error message on the login screen |
| Security | Passwords are never stored by the app. Authentication is fully handled by Firebase |

### 3.2 Dashboard Module
**Related requirements:** FR-03
**Related CI:** CI-SRC-002

Displays a summary of the logged in user's assignments, with upcoming and overdue tasks shown first. Data is read in real time so the dashboard updates whenever an assignment changes.

### 3.3 Assignment Management Module (CRUD)
**Related requirements:** FR-04, FR-05, FR-06, FR-07
**Related CI:** CI-SRC-002

| Operation | Design |
|---|---|
| Create | User fills in title, course name, due date, priority and notes. A new document is added to the `assignments` collection with the user's `userId` |
| Read | Assignments are queried by `userId` and sorted by `dueDate`. A search box filters the list by title or course name |
| Update | User edits an existing assignment or marks it completed. The same document is updated and `updatedAt` is refreshed |
| Delete | User confirms deletion and the document is removed from the collection |

### 3.4 Calendar Module
**Related requirements:** FR-08
**Related CI:** CI-SRC-002

Shows a monthly calendar. Dates with assignments due are marked. Tapping a date lists the assignments due on that day.

### 3.5 Settings Module
**Related requirements:** FR-09

Allows the user to view account information and turn notifications on or off. The preference is saved in the `notificationsEnabled` field of the user record.

### 3.6 Notification Module
**Related requirements:** FR-10

When an assignment is created or updated, a local reminder is scheduled before its due date. A notification is also shown when an assignment becomes overdue. Notification permission is requested on first launch.

### 3.7 Logout Module
**Related requirements:** FR-11

Signs the user out from Firebase Authentication (and Google Sign In if used), clears the session and returns to the login screen.

### 3.8 PDF Export Module (FR-12, CR-002)

*Component:* lib/services/pdf_export_service.dart

*Flow:*
1. Student taps the Export to PDF icon on the Assignment List screen
2. The app reads the current user's assignments from Firestore (same query and same security rules as FR-04)
3. PdfExportService.buildRows() converts each assignment into a table row
4. PdfExportService.exportAssignments() builds an A4 PDF using the pdf package
5. The printing package opens the system share sheet so the student can save, print or share the file

*Security:* No new Firestore collection or rule is required. The PDF is generated on the device and only contains the user's own data.

*Dependencies added:* pdf, printing (CI-CFG-002)

## 4. Data Design

The data model is shown in the ERD below. One user can own many assignments.

![Entity Relationship Diagram](ERD_v1.0.png)

| Collection | Key Fields | Notes |
|---|---|---|
| `users` | userId (PK), name, email, authProvider, notificationsEnabled, createdAt | userId follows the Firebase Authentication UID |
| `assignments` | assignmentId (PK), userId (FK), title, courseName, dueDate, priority, notes, isCompleted, createdAt, updatedAt | Every query filters by userId so users only see their own data (NFR-02) |

## 5. Use Case Design

![Use Case Diagram](UseCase_v1.0.png)

| Actor | Description |
|---|---|
| Student | The only human user. Performs all main functions of the application |
| Firebase Authentication | External system that validates login credentials |
| Notification Service | External system that delivers deadline reminders |

## 6. Design Traceability

| Requirement | Module | SDD Section | Source Code CI |
|---|---|---|---|
| FR-01, FR-02 | Authentication | 3.1 | CI-SRC-001 |
| FR-03 | Dashboard | 3.2 | CI-SRC-002 |
| FR-04 to FR-07 | Assignment Management | 3.3 | CI-SRC-002 |
| FR-08 | Calendar | 3.4 | CI-SRC-002 |
| FR-09 | Settings | 3.5 | CI-SRC-002 |
| FR-10 | Notification | 3.6 | CI-SRC-002 |
| FR-11 | Logout | 3.7 | CI-SRC-001 |
| NFR-02, NFR-03 | Authentication, Data Design | 3.1, 4 | CI-SRC-001 |

## 7. Approval

| Role | Name | Decision | Date |
|---|---|---|---|
| Project Manager | haya | Approved | 9/12/2026 |
| System / Security Architect | asyraf | Approved | 9/12/2026 |

## Revision History
| Version | Date | Change | CR | Author
| --- | --- | --- | --- | --- |
| 1.0 | 9 Dec 2026 | Initial Requirement baseline | N/A | Asyraf |
| 1.1 | 18 Dec 2026 | Added FR-12 Export to PDF | CR-002 | Asyraf |
