# Mini Improvement Box v1 — Requirements Specification

**Version**: 1.0
**Date**: 2026-05-12
**Status**: Finalized (all open items resolved)

---

## 1. System Overview

A small-scale web application for internal trial use that accepts improvement suggestions.
General users submit suggestions; admins review them and manage their statuses.
v1 is intentionally minimal to enable early release and hypothesis validation.
UI language is English only. Public deployment is out of scope; the v1 deliverable is a working Docker Compose setup.

---

## 2. User Roles and Permissions

| Role | Description | Permissions |
|---|---|---|
| General User | Submits improvement suggestions. No login required; anonymous posting allowed. | Submit suggestions only |
| Admin | Reviews and manages submitted suggestions | View list, view detail, change status |

---

## 3. Functional Requirements

### 3.1 General User Features

#### FR-U-01: Submit a Suggestion

**Input fields**

| Field | Type | Required | Constraints | Description |
|---|---|---|---|---|
| title | Text | Yes | Max 100 characters | Suggestion title |
| body | Long text | Yes | Max 2,000 characters | Detailed description |
| submitter_name | Text | No | Max 50 characters | Poster's name. Blank = treated as "Anonymous" |
| submitter_contact | Text | No | Max 200 characters | Contact info (email, etc.). No format validation |

**Rules**
- No login required; anonymous posting is allowed
- No confirmation screen — single-step submission
- After a successful submission, display a success message or completion page
- General users cannot view or track their submitted suggestions after posting
- No email notifications of any kind

**Validation**
- title: required, max 100 characters
- body: required, max 2,000 characters
- submitter_name: optional, max 50 characters
- submitter_contact: optional, max 200 characters, no format check
- CSRF protection via framework default

---

### 3.2 Admin Features

#### FR-A-01: Admin Login
- Admins authenticate with email address + password
- No self-registration UI; accounts are created via seed data or an admin script
- Unauthenticated access to admin pages redirects to the login screen

#### FR-A-02: View Suggestion List
- Displays all submitted suggestions in list form
- Columns: Suggestion ID, Title, Submitted by (blank → "Anonymous"), Submitted at, Status
- Sort order: newest first (descending by `created_at`)
- Pagination: 20 items per page
- No search, filter, or sort controls in v1

#### FR-A-03: View Suggestion Detail
- Clicking a suggestion in the list opens its detail page
- Displays all input fields (title, body, submitter_name, submitter_contact) + submitted_at + current status

#### FR-A-04: Change Status
- Admins can change a suggestion's status to any valid status value
- No strict transition rules enforced

**Status values**

| Value | Display name | Description |
|---|---|---|
| `new` | New | Initial status assigned on submission |
| `reviewing` | Reviewing | Admin is reviewing the suggestion |
| `planned` | Planned | Decided to implement |
| `done` | Done | Implementation complete |
| `declined` | Declined | Decided not to implement |

**Rules**
- Initial status on submission: `new`
- Admins may change to any of the five statuses freely

#### Admin features explicitly excluded from v1
- Admin comments, internal notes, or reply messages to submitters
- Deletion of suggestions via the UI (handled as a manual DB operation if needed)

---

## 4. Non-Functional Requirements

### 4.1 Scale
- Target: small-scale internal trial
- Expected volume: a few to tens of submissions per month
- Expected admins: 1–5
- Public or general internet access: out of scope

### 4.2 Security
- Admin pages are protected by login authentication (redirect to login when unauthenticated)
- HTTPS is assumed in the deployment environment
- CSRF protection via Rails default mechanism
- No CAPTCHA or advanced spam prevention (small internal trial)
- Passwords stored as bcrypt hashes

### 4.3 Performance
- Target: pages render within 3 seconds under normal conditions
- High availability / high-load handling: out of scope

### 4.4 Browser Support
- Modern browsers (latest Chrome, Firefox, Safari, Edge)
- No specific version targets required

### 4.5 UI Language
- English only. Internationalization (i18n) is out of scope.

### 4.6 Data Retention and Backup

| Item | Policy |
|---|---|
| Retention period | 90 days after end of trial |
| Backup frequency | Daily |
| Backup generations | 14 |
| Backup encryption | Required |
| Detailed runbook | To be defined in a separate operations document |

---

## 5. Technology Stack

Selected to prioritize development speed, simplicity, and maintainability for a small-scale internal app.

| Layer | Technology | Rationale |
|---|---|---|
| Language | Ruby 3.3+ | High productivity; well-suited for small CRUD apps |
| Framework | Ruby on Rails 8.x (full-stack) | CSRF, auth, ORM, and pagination covered by default or lightweight gems |
| Database | PostgreSQL 16 | Reliability, backup-friendly, strong Rails compatibility |
| Frontend | ERB (server-side rendering) + Tailwind CSS v3 | No JS framework needed; requirements are met with SSR |
| Authentication | Rails built-in `has_secure_password` | Devise is overkill for v1 |
| Pagination | Pagy gem | Lightweight and fast |
| Web server | Puma | Rails default |
| Container | Docker + Docker Compose | Reproducible environment; v1 deliverable is a working Compose setup |
| VPS / cloud selection | Out of v1 scope (deferred to post-trial operations decision) | |

**Notes**
- SPA frameworks (React, Vue, etc.) are over-engineered for v1 requirements
- Raw SQL is not used; ActiveRecord handles all DB operations
- External IdP / SSO is out of scope

---

## 6. Explicitly Out of Scope (v1)

- Post-submission tracking or viewing by general users
- Email notifications (submission confirmation, status change alerts)
- Submission confirmation screen
- Admin comments, internal notes, or reply messages
- UI-based deletion of suggestions
- Search, filter, or sort on the suggestion list
- CAPTCHA or advanced spam protection
- Voting or public display of other users' suggestions
- External service integrations (Slack, Jira, etc.)
- Internationalization (i18n)
- High availability / redundancy
- Mobile application
- Public deployment; VPS / cloud selection

---

## 7. Assumptions

- The app is designed for small-scale internal trial; high-traffic handling is out of v1 scope
- v1 deliverable: runnable via `docker compose up`
- HTTPS configuration and VPS selection are handled in a subsequent phase
- Admin accounts are pre-created via seed data or an admin script
- Detailed data retention and backup runbooks are defined in a separate document
- v1 prioritizes minimal scope, early release, and hypothesis validation

---

## 8. Risks

| # | Risk | Impact | Mitigation |
|---|---|---|---|
| R-01 | Spam / abusive submissions | Increased admin overhead | Handled operationally in v1; consider CAPTCHA in v2+ |
| R-02 | Inappropriate content | Risk of defamation or personal data exposure | Establish usage guidelines; deletion via direct DB operation |
| R-03 | Unauthorized access to admin account | Full data exposure | Enforce strong passwords; consider 2FA in v2+ |
| R-04 | Personal data handling | Legal risk (privacy regulations) | Clarify purpose of collecting `submitter_contact`; delete data after 90-day retention period |
| R-05 | Scope creep | Cost and schedule overrun | Lock v1 scope with this document |
| R-06 | Data not deleted after trial | Unnecessary retention of personal data | Define and follow the 90-day deletion runbook |
| R-07 | No backup leads to data loss on failure | Total loss of suggestions | Configure daily backup (14 generations, encrypted) at initial setup |
| R-08 | Admin account lockout | Unable to access admin panel | Prepare and document an account recovery script |

---

## 9. Next Steps

1. Sign off on this document (v1.0)
2. Complete basic design (screen wireframes, data model, routing)
3. Estimate development effort and schedule
4. Begin implementation
5. (Post-v1) HTTPS setup, VPS / cloud selection, deployment runbook
6. (Post-v1) Backup runbook and data deletion procedure
