# Configuration Item (CI) Register

| Item | Detail |
|---|---|
| Project | EduTracker |
| Version | 1.0 |
| Maintained by | Hayatun Syamilah Binti Haidzir Sham, Configuration Manager |
| Date | 16/12/2026 |

## 1. Naming and Versioning Convention

| Element | Convention | Example |
|---|---|---|
| CI ID | CI-[TYPE]-[NUMBER] | CI-REQ-001 |
| Type codes | REQ (Requirement), DES (Design), SRC (Source Code), CFG (Configuration), DB (Database), TST (Test), DOC (Release Document) | CI-TST-001 |
| Document file name | [Name]_v[Major].[Minor].[ext] | SRS_v1.0.md |
| Document version | Minor +0.1 for approved CR changes, Major +1.0 for full rework | 1.0 to 1.1 |
| Release version | Semantic Versioning MAJOR.MINOR.PATCH | v1.0.0, v1.1.0 |
| Baseline tag | v[Version]-[stage] | v1.0.0-req, v1.0.0-des, v1.0.0-prod |
| Branch name | feature/[name] or hotfix/[CR-ID]-[name] | hotfix/CR-001-login-bug |

## 2. Configuration Items

| CI ID | Name | Type | Location | Version | Owner | Baseline | Status |
|---|---|---|---|---|---|---|---|
| CI-REQ-001 | Software Requirement Specification | Requirement | docs/requirements/SRS_v1.0.md | 1.1 | System Architect | v1.0.0-req | Baselined |
| CI-REQ-002 | User Requirements | Requirement | docs/requirements/UserReq_v1.0.md | 1.1 | Project Manager | v1.0.0-req | Baselined |
| CI-DES-001 | System Architecture Diagram | Design | docs/design/Architecture_v1.0.png | 1.1 | System Architect | v1.0.0-des | Baselined |
| CI-DES-002 | Entity Relationship Diagram | Design | docs/design/ERD_v1.0.png | 1.1 | System Architect | v1.0.0-des | Baselined |
| CI-DES-003 | Use Case Diagram | Design | docs/design/UseCase_v1.0.png | 1.1 | System Architect | v1.0.0-des | Baselined |
| CI-DES-004 | Software Design Document | Design | docs/design/SDD_v1.0.md | 1.1 | System Architect | v1.0.0-des | Baselined |
| CI-SRC-001 | Authentication Module | Source Code | lib/utils/validators.dart, lib/screens/login_screen.dart | 1.1 | Lead Developer | v1.0.0-prod | Baselined |
| CI-SRC-002 | Assignment, Dashboard and Calendar Modules | Source Code | lib/ | 1.1 | Lead Developer | v1.0.0-prod | Baselined |
| CI-CFG-001 | CI Pipeline Configuration | Configuration (YAML) | .github/workflows/ci.yml | 1.1 | QA Lead | v1.0.0-prod | Baselined |
| CI-CFG-002 | Package Configuration | Configuration (YAML) | pubspec.yaml | 1.1 | Lead Developer | v1.0.0-prod | Baselined |
| CI-DB-001 | Firestore Security Rules | Database Script | database/firestore.rules | 1.1 | System Architect | v1.0.0-prod | Baselined |
| CI-TST-001 | Test Case Document | Test | docs/test/TestCases_v1.0.md | 1.1 | QA Lead | v1.0.0-prod | Baselined |
| CI-TST-002 | Automated Unit Tests | Test | test/validators_test.dart | 1.1 | QA Lead | v1.0.0-prod | Baselined |
| CI-DOC-001 | Release Notes | Release Document | RELEASE_NOTES_v1.0.0.md | 1.1.0 | Configuration Manager | v1.0.0-prod | Baselined |

## 3. Change History
| Date | CI ID | Old Version | New Version | Change Request | Changed by |
|---|---|---|---|---|---|
| | | | | | |

| Item | Detail |
|---|---|
| Project | EduTracker |
| Version | 1.0 |
| Maintained by | [Hayatun Syamilah Binti Haidzir Sham], Configuration Manager |
| Date | [16/12/2026] |

