# Mini Improvement Box v1 — Development Roadmap

**Version**: 1.0
**Date**: 2026-05-12
**Based on**: requirements_v1.md v1.0, basic_design_v1.md v1.2

---

## Overview

| Milestone | Description | Est. Effort |
|---|---|---|
| M0 | Project Bootstrap | 0.5 day |
| M1 | Data Layer | 0.5 day |
| M2 | Routing & Layouts | 0.5 day |
| M3 | General User Flow | 1.0 day |
| M4 | Admin Authentication | 1.0 day |
| M5 | Admin Suggestion Management | 1.5 days |
| M6 | Error Handling & Security Hardening | 0.5 day |
| M7 | End-to-End Verification | 0.5 day |
| **Total** | | **~6 working days** |

Estimates assume a developer familiar with Ruby on Rails.
Add 50–100 % buffer for onboarding or context switching.

---

## Dependencies Between Milestones

```
M0 (Bootstrap)
  └── M1 (Data Layer)
        └── M2 (Routing & Layouts)
              ├── M3 (General User Flow)
              │     └── M5 (Admin Suggestion Management) ─┐
              └── M4 (Admin Auth)                         │
                    └── M5 (Admin Suggestion Management) ─┘
                          └── M6 (Hardening)
                                └── M7 (Verification)
```

M3 and M4 can be developed in parallel once M2 is complete.

---

## M0 — Project Bootstrap

**Goal**: A runnable Rails app in Docker Compose that connects to PostgreSQL.

### Tasks

- [ ] `rails new` with flags: no JS bundler, no default test framework (or keep Minitest)
- [ ] Add `tailwindcss-rails` gem; run installer (`rails tailwindcss:install`)
- [ ] Write `Dockerfile` (ruby:3.3-slim, no Node — standalone Tailwind binary is bundled in the gem)
- [ ] Write `docker-compose.yml` (app + db; healthcheck on db)
- [ ] Write `.env.example` with all required variables
- [ ] Configure `config/database.yml` to read `DATABASE_URL` from env
- [ ] Add `.env` to `.gitignore`

### Definition of Done

```sh
cp .env.example .env
docker compose build
docker compose up -d
docker compose exec app rails db:create
# → "Created database 'miniimpbox_development'"
```
Both containers running; `rails db:create` succeeds; no errors in app logs.

---

## M1 — Data Layer

**Goal**: Tables, models, and seed are in place and verified in the console.

### Tasks

- [ ] Migration: `create_admins` (email, password_digest)
- [ ] Migration: `create_suggestions` (title, body, submitter_name, submitter_contact, status)
  - `status` default: `'new'`
  - Index on `created_at DESC`
- [ ] `Admin` model: `has_secure_password`, validations (email presence/uniqueness, password min 8 chars)
- [ ] `Suggestion` model: validations, `STATUSES` constant, `scope :recent`, `display_name` helper
- [ ] `db/seeds.rb`: read `SEED_ADMIN_EMAIL` and `SEED_ADMIN_PASSWORD` from env; use `find_or_create_by!`

### Definition of Done

```sh
docker compose exec app rails db:migrate db:seed
docker compose exec app rails runner "puts Suggestion.count; puts Admin.count"
# → 0 / 1
```
Migrations run cleanly; seed creates exactly one admin; model validations pass in console.

---

## M2 — Routing & Layouts

**Goal**: All routes are wired up; layouts render without errors.

### Tasks

- [ ] Configure `config/routes.rb` per basic design §6.2
- [ ] `layouts/application.html.erb`: minimal header ("Mini Improvement Box"), Tailwind base
- [ ] `layouts/admin.html.erb`: admin header with "Log out" link, flash message area
- [ ] Stub all controller actions (raise `NotImplementedError` or render blank view) so routes resolve without crashes
- [ ] Verify all routes with `rails routes`

### Definition of Done

`rails routes` output matches the route table in basic_design_v1.md §6.1.
No routing errors on any listed path.

---

## M3 — General User Flow

**Goal**: A general user can submit a suggestion; validation errors display correctly; the PRG redirect works.

### Tasks

- [ ] `SuggestionsController#new` — render suggestion form
- [ ] `SuggestionsController#create` — validate and save; redirect to `complete` on success; re-render `new` on failure
- [ ] `SuggestionsController#complete` — render completion page (direct GET also works)
- [ ] `views/suggestions/new.html.erb` (P-01):
  - Form with four fields (title, body, submitter_name, submitter_contact)
  - `maxlength` attributes on all inputs
  - `*` markers on required fields
  - Placeholder text on optional fields
  - Error message block at top (shown only on failure, lists all errors)
- [ ] `views/suggestions/complete.html.erb` (P-02):
  - Thank-you message
  - "Submit Another Suggestion" link → `/`

### Definition of Done

- Submitting a valid form → saved to DB, redirected to P-02
- Reloading P-02 does not re-submit (PRG)
- Submitting with blank title + body → P-01 re-rendered with both error messages and input preserved
- `submitter_name` left blank → `Suggestion#display_name` returns `"Anonymous"`

---

## M4 — Admin Authentication

**Goal**: Admins can log in and out; unauthenticated access is blocked; sessions expire after 8 hours of inactivity.

### Tasks

- [ ] `Admin::BaseController`:
  - `before_action :require_admin`
  - `require_admin`: check `session[:admin_id]`; check `session[:admin_last_active_at]` against 8-hour threshold; update timestamp on each valid request; redirect to login with flash on expiry
  - `SESSION_TIMEOUT = 8.hours` constant
- [ ] `Admin::SessionsController#new` — render login form
- [ ] `Admin::SessionsController#create` — authenticate; set `session[:admin_id]` and `session[:admin_last_active_at]`; redirect to list; on failure redirect back with flash
- [ ] `Admin::SessionsController#destroy` — `reset_session`; redirect to login
- [ ] `views/admin/sessions/new.html.erb` (A-01):
  - Email + Password fields
  - Flash error area
  - "Log in" button
- [ ] Redirect authenticated admin away from A-01 → A-02

### Definition of Done

- Correct credentials → session set, redirected to A-02
- Wrong credentials → "Invalid email or password." flash; no session set
- `GET /admin/suggestions` without session → redirect to A-01
- After login, manually set `session[:admin_last_active_at]` to 8h+ ago in console → next request redirects to A-01 with expiry message
- Logout clears session; back-button after logout still redirects to A-01

---

## M5 — Admin Suggestion Management

**Goal**: Admins can view the paginated suggestion list, open detail pages, and change statuses.

### Tasks

- [ ] `Admin::SuggestionsController#index` — `pagy(Suggestion.recent, limit: 20)`
- [ ] `Admin::SuggestionsController#show` — `Suggestion.find(params[:id])`
- [ ] `Admin::SuggestionsController#update` — update `status` only (Strong Parameters); redirect to show with flash on success; re-render show on failure
- [ ] `views/admin/suggestions/index.html.erb` (A-02):
  - Table: #, Title (link), Submitted by, Submitted at, Status badge
  - Pagy pagination controls
  - "No suggestions yet." on empty list
- [ ] `views/admin/suggestions/show.html.erb` (A-03):
  - Display all fields (blank `submitter_name` → "Anonymous"; blank `submitter_contact` → "—")
  - `body` rendered with line breaks preserved (`simple_format` or `white-space: pre-wrap`)
  - Status badge
  - Status change form (select from `Suggestion::STATUSES`, "Update Status" button)
  - Flash success message area
  - "← Back to list" link
- [ ] Status badge colors (Tailwind classes):

| Status | Color |
|---|---|
| new | Blue |
| reviewing | Yellow |
| planned | Purple |
| done | Green |
| declined | Gray |

### Definition of Done

- List shows suggestions newest-first with correct column values
- Pagination: 21+ suggestions → two pages; navigation works
- Empty list → "No suggestions yet."
- Blank submitter_name → "Anonymous" in list and detail
- Detail shows all fields; body line breaks are visible
- Status update → redirected back to same detail page with "Status updated successfully." flash
- Invalid status value → validation error (no crash)

---

## M6 — Error Handling & Security Hardening

**Goal**: All error cases are handled gracefully; security basics are confirmed.

### Tasks

- [ ] Rescue `ActiveRecord::RecordNotFound` for unknown suggestion IDs → 404 response
- [ ] Confirm CSRF tokens are present on all forms (inspect source)
- [ ] Confirm no `html_safe` / `raw` calls outside of intentional layout use
- [ ] Confirm `body` content is HTML-escaped (no XSS via suggestion body)
- [ ] Confirm `suggestion_params` in `Admin::SuggestionsController` permits `status` only
- [ ] Set `config.consider_all_requests_local = false` in `config/environments/production.rb` (generic error pages in prod)
- [ ] Verify `.env` is not tracked by git (`git status` check)

### Definition of Done

- `GET /admin/suggestions/99999` (non-existent) → 404 page, no 500
- Submitting `<script>alert(1)</script>` as suggestion title → rendered as escaped text, not executed
- `git status` does not list `.env`

---

## M7 — End-to-End Verification

**Goal**: All user stories pass on a clean Docker Compose startup. Ready for internal trial handoff.

### Acceptance Checklist

**Setup**
- [ ] `cp .env.example .env && docker compose build && docker compose up -d` completes without errors
- [ ] `docker compose exec app rails db:create db:migrate db:seed` completes without errors
- [ ] App is accessible at `http://localhost:3000`

**General User Flow**
- [ ] `GET /` renders the suggestion form
- [ ] Submitting empty form shows validation errors; input is preserved
- [ ] Submitting a valid form → redirected to P-02; suggestion saved in DB
- [ ] Reloading P-02 does not create a duplicate suggestion
- [ ] "Submit Another Suggestion" link returns to form

**Admin Flow**
- [ ] `GET /admin/login` renders the login form
- [ ] Login with wrong password → "Invalid email or password." flash
- [ ] Login with correct credentials → redirected to A-02
- [ ] A-02 shows submitted suggestions, newest first
- [ ] A-02 paginates at 20 items per page
- [ ] Clicking a row opens A-03 with full detail
- [ ] `submitter_name` empty → "Anonymous" shown
- [ ] `submitter_contact` empty → "—" shown
- [ ] Multi-line body → line breaks visible on A-03
- [ ] Status change → "Status updated successfully." flash; badge updates
- [ ] "← Back to list" returns to A-02
- [ ] "Log out" clears session; back-button returns to A-01

**Security**
- [ ] `GET /admin/suggestions` without login → redirect to A-01
- [ ] Session expiry: simulate via console then next request → "Your session has expired." flash, redirect to A-01
- [ ] Suggestion with `<script>` content → no XSS

### Definition of Done

All checklist items pass. Docker Compose setup is reproducible from scratch. Internal trial can begin.

---

## Post-v1 Backlog (Out of Current Scope)

These items are deferred and not part of the v1 roadmap.

| Item | Notes |
|---|---|
| Nginx + HTTPS setup | Required before any public or non-localhost access |
| VPS / cloud deployment | Infrastructure decision deferred post-trial |
| Backup runbook | Daily backup, 14 generations, encrypted — runbook to be written |
| Data deletion procedure | 90-day retention after end of trial |
| Admin 2FA | Consider in v2+ if access risk increases |
| Search / filter / sort on suggestion list | v2+ based on trial feedback |
| Status change audit log | Track who changed what and when |
| Email notifications | Submission confirmation, status change alerts |
| CAPTCHA | If spam becomes a problem post-trial |
