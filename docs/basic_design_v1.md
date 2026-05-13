# Mini Improvement Box v1 — Basic Design

**Version**: 1.2
**Date**: 2026-05-12
**Based on**: requirements_v1.md v1.0

---

## 1. System Architecture

### 1.1 Overview

```
[Browser]
    |
    | HTTP (dev: localhost:3000)
    |
[Docker Compose]
    |
    +-- [app]  Ruby on Rails 8.x (Puma)
    |       |
    |       +-- ERB + Tailwind CSS (server-side rendering)
    |       +-- ActiveRecord (ORM)
    |
    +-- [db]   PostgreSQL 16
                  |
                  +-- Volume: postgres_data (persistent)
```

- v1 is a 2-container Docker Compose setup (app / db)
- No reverse proxy (Nginx) in v1; add at production deployment time
- All requests are handled directly by the Rails app (Puma)

### 1.2 Container Summary

| Container | Image | Role | Exposed Port |
|---|---|---|---|
| app | ruby:3.3-slim (custom build) | Rails app / Puma | 3000 |
| db | postgres:16 | PostgreSQL | Not exposed (app-internal only) |

---

## 2. Screen List

| Screen ID | Screen Name | URL | User | FR |
|---|---|---|---|---|
| P-01 | Suggestion Form | `GET /` | General User | FR-U-01 |
| P-02 | Submission Complete | `GET /suggestions/complete` | General User | FR-U-01 |
| A-01 | Admin Login | `GET /admin/login` | Admin | FR-A-01 |
| A-02 | Suggestion List | `GET /admin/suggestions` | Admin | FR-A-02 |
| A-03 | Suggestion Detail | `GET /admin/suggestions/:id` | Admin | FR-A-03, FR-A-04 |

---

## 3. Screen Flow

```
[General User]

  P-01  Suggestion Form
    |
    | POST /suggestions  (validation passes)
    |
    v
  P-02  Submission Complete
    |
    | "Submit another suggestion" link
    |
    v
  P-01  Suggestion Form

  * On validation failure: re-render P-01 with preserved input and error messages


[Admin]

  A-01  Admin Login
    |
    | POST /admin/login  (auth success)
    |
    v
  A-02  Suggestion List
    |  |
    |  | "Log out" → DELETE /admin/logout → A-01
    |
    | Row click
    |
    v
  A-03  Suggestion Detail
    |  |
    |  | "← Back to list" → A-02
    |
    | PATCH /admin/suggestions/:id  (status update)
    |
    v
  A-03  Suggestion Detail  (redirect with flash message)

  * Unauthenticated access to /admin/* → redirect to A-01
  * Authenticated access to A-01 → redirect to A-02
```

---

## 4. Screen Design

### P-01: Suggestion Form (`GET /`)

```
┌─────────────────────────────────────────────────┐
│  Mini Improvement Box                           │
│─────────────────────────────────────────────────│
│  Share Your Idea                                │
│                                                 │
│  [Shown only on validation error]               │
│  ┌─────────────────────────────────────────┐   │
│  │ • Title can't be blank                  │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  Title *                                        │
│  ┌─────────────────────────────────────────┐   │
│  │                                         │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  Your Idea *                                    │
│  ┌─────────────────────────────────────────┐   │
│  │                                         │   │
│  │                                         │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  Your Name  (optional)                          │
│  ┌─────────────────────────────────────────┐   │
│  │ placeholder: Leave blank to post anon.. │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  Contact  (optional)                            │
│  ┌─────────────────────────────────────────┐   │
│  │ placeholder: Email or any contact info  │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  [ Submit Suggestion ]                          │
└─────────────────────────────────────────────────┘
```

- `*` denotes required fields
- On validation failure: re-render the same page with input preserved and error messages shown at the top
- `maxlength` attributes set on all inputs to enforce character limits in the browser

---

### P-02: Submission Complete (`GET /suggestions/complete`)

```
┌─────────────────────────────────────────────────┐
│  Mini Improvement Box                           │
│─────────────────────────────────────────────────│
│                                                 │
│  Thank you for your suggestion!                 │
│                                                 │
│  Your idea has been received.                   │
│  We appreciate your feedback.                   │
│                                                 │
│  [ Submit Another Suggestion ]                  │
│                                                 │
└─────────────────────────────────────────────────┘
```

- Displayed after a successful `POST /suggestions` (Post/Redirect/Get pattern)
- Direct `GET` access is also allowed (no error on page reload)

---

### A-01: Admin Login (`GET /admin/login`)

```
┌─────────────────────────────────────────────────┐
│  Admin Login                                    │
│─────────────────────────────────────────────────│
│                                                 │
│  [Shown only on auth failure]                   │
│  Invalid email or password.                     │
│                                                 │
│  Email                                          │
│  ┌─────────────────────────────────────────┐   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  Password                                       │
│  ┌─────────────────────────────────────────┐   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  [ Log in ]                                     │
└─────────────────────────────────────────────────┘
```

- On auth failure: show flash message "Invalid email or password." (do not reveal which field was wrong)

---

### A-02: Suggestion List (`GET /admin/suggestions`)

```
┌─────────────────────────────────────────────────────────────────┐
│  Mini Improvement Box — Admin                  [ Log out ]      │
│─────────────────────────────────────────────────────────────────│
│  Suggestions                                                    │
│─────────────────────────────────────────────────────────────────│
│  #  │ Title              │ Submitted by │ Submitted at │ Status  │
│─────┼────────────────────┼──────────────┼──────────────┼─────────│
│  42 │ Improve login UX   │ Alice        │ 2026-05-12   │ New     │
│  41 │ Add dark mode      │ Anonymous    │ 2026-05-11   │ Review..│
│  40 │ Fix report export  │ Bob          │ 2026-05-10   │ Done    │
│─────────────────────────────────────────────────────────────────│
│  « Prev   Page 1 of 3   Next »                                  │
└─────────────────────────────────────────────────────────────────┘
```

- Title column is a link to A-03
- Status displayed as a color-coded badge (see §4.1 below)
- When empty: show "No suggestions yet."

#### 4.1 Status Badge Colors

| Status | Badge color |
|---|---|
| new | Blue |
| reviewing | Yellow |
| planned | Purple |
| done | Green |
| declined | Gray |

---

### A-03: Suggestion Detail (`GET /admin/suggestions/:id`)

```
┌─────────────────────────────────────────────────────────────────┐
│  Mini Improvement Box — Admin                  [ Log out ]      │
│─────────────────────────────────────────────────────────────────│
│  ← Back to list                                                 │
│─────────────────────────────────────────────────────────────────│
│  [Shown after status update]                                    │
│  Status updated successfully.                                   │
│─────────────────────────────────────────────────────────────────│
│  Improve login UX                              [New]            │
│                                                                 │
│  Submitted by:   Alice                                          │
│  Contact:        alice@example.com                              │
│  Submitted at:   2026-05-12 10:30                               │
│─────────────────────────────────────────────────────────────────│
│  The current login page is confusing because...                 │
│  (full body text, line breaks preserved)                        │
│─────────────────────────────────────────────────────────────────│
│  Change Status                                                  │
│  ┌───────────────┐                                              │
│  │ New         ▼ │  [ Update Status ]                           │
│  └───────────────┘                                              │
└─────────────────────────────────────────────────────────────────┘
```

- `submitter_name` blank → show "Anonymous"
- `submitter_contact` blank → show "—"
- `body` text rendered with line breaks preserved (`white-space: pre-wrap` or Rails `simple_format`)
- After status update: redirect to same page with flash message (PRG pattern)

---

## 5. Data Model

### 5.1 Entity Relationship

```
┌─────────────┐
│   admins    │
│─────────────│
│ id (PK)     │
│ email       │ UNIQUE
│ password_   │
│   digest    │
│ created_at  │
│ updated_at  │
└─────────────┘

┌──────────────────┐
│   suggestions    │
│──────────────────│
│ id (PK)          │
│ title            │ NOT NULL
│ body             │ NOT NULL
│ submitter_name   │ NULL
│ submitter_contact│ NULL
│ status           │ NOT NULL, DEFAULT 'new'
│ created_at       │ NOT NULL
│ updated_at       │ NOT NULL
└──────────────────┘
```

No relationship between `admins` and `suggestions` — v1 does not track which admin reviewed which suggestion.

---

### 5.2 Table Definitions

#### `admins`

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| id | bigint | NOT NULL | auto | PK |
| email | varchar(255) | NOT NULL | — | Login email |
| password_digest | varchar(255) | NOT NULL | — | bcrypt hash |
| created_at | timestamp | NOT NULL | — | |
| updated_at | timestamp | NOT NULL | — | |

**Indexes**
- `UNIQUE INDEX` on `email`

---

#### `suggestions`

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| id | bigint | NOT NULL | auto | PK |
| title | varchar(100) | NOT NULL | — | Max 100 chars |
| body | text | NOT NULL | — | Max 2,000 chars enforced at app layer |
| submitter_name | varchar(50) | NULL | NULL | Blank = anonymous |
| submitter_contact | varchar(200) | NULL | NULL | |
| status | varchar(20) | NOT NULL | `'new'` | |
| created_at | timestamp | NOT NULL | — | Used for list sort |
| updated_at | timestamp | NOT NULL | — | |

**Indexes**
- `INDEX` on `created_at DESC` (list sort)

**Status constraint**
Enforced at model layer (`validates :status, inclusion:`) rather than a DB-level CHECK constraint, to keep migrations simple if statuses need to change.

---

### 5.3 Model Definitions

```ruby
# app/models/suggestion.rb
class Suggestion < ApplicationRecord
  STATUSES = %w[new reviewing planned done declined].freeze

  validates :title, presence: true, length: { maximum: 100 }
  validates :body,  presence: true, length: { maximum: 2000 }
  validates :submitter_name,    length: { maximum: 50  }, allow_blank: true
  validates :submitter_contact, length: { maximum: 200 }, allow_blank: true
  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  def display_name
    submitter_name.presence || "Anonymous"
  end
end
```

```ruby
# app/models/admin.rb
class Admin < ApplicationRecord
  has_secure_password
  validates :email,    presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
end
```

---

## 6. URL Design / Routing

### 6.1 Route Table

| Method | Path | Controller#Action | Description |
|---|---|---|---|
| GET | `/` | `suggestions#new` | Suggestion form |
| POST | `/suggestions` | `suggestions#create` | Submit a suggestion |
| GET | `/suggestions/complete` | `suggestions#complete` | Submission complete page |
| GET | `/admin/login` | `admin/sessions#new` | Admin login form |
| POST | `/admin/login` | `admin/sessions#create` | Admin login |
| DELETE | `/admin/logout` | `admin/sessions#destroy` | Admin logout |
| GET | `/admin/suggestions` | `admin/suggestions#index` | Suggestion list |
| GET | `/admin/suggestions/:id` | `admin/suggestions#show` | Suggestion detail |
| PATCH | `/admin/suggestions/:id` | `admin/suggestions#update` | Change status |

### 6.2 routes.rb (summary)

```ruby
Rails.application.routes.draw do
  root "suggestions#new"

  resources :suggestions, only: [:create] do
    collection { get :complete }
  end

  namespace :admin do
    get    "login",  to: "sessions#new"
    post   "login",  to: "sessions#create"
    delete "logout", to: "sessions#destroy"

    resources :suggestions, only: [:index, :show, :update]
  end
end
```

---

## 7. Application Structure

### 7.1 Directory Layout (key files)

```
app/
  controllers/
    suggestions_controller.rb          # new, create, complete
    admin/
      base_controller.rb               # shared before_action :require_admin
      sessions_controller.rb           # new, create, destroy
      suggestions_controller.rb        # index, show, update
  models/
    suggestion.rb
    admin.rb
  views/
    suggestions/
      new.html.erb                     # P-01 Suggestion form
      complete.html.erb                # P-02 Submission complete
    admin/
      sessions/
        new.html.erb                   # A-01 Admin login
      suggestions/
        index.html.erb                 # A-02 Suggestion list
        show.html.erb                  # A-03 Suggestion detail
    layouts/
      application.html.erb             # Layout for general users
      admin.html.erb                   # Layout for admin pages

db/
  migrate/
    YYYYMMDDHHMMSS_create_admins.rb
    YYYYMMDDHHMMSS_create_suggestions.rb
  seeds.rb                             # Creates initial admin account

config/
  routes.rb
  database.yml

Dockerfile
docker-compose.yml
.env.example                           # Template (actual .env excluded from git)
```

### 7.2 Controller Design

```ruby
# Admin::BaseController — shared auth guard for all admin pages
class Admin::BaseController < ApplicationController
  before_action :require_admin

  private

  def require_admin
    redirect_to admin_login_path unless session[:admin_id]
  end

  def current_admin
    @current_admin ||= Admin.find_by(id: session[:admin_id])
  end
end

# Admin::SuggestionsController
class Admin::SuggestionsController < Admin::BaseController
  def index
    @pagy, @suggestions = pagy(Suggestion.recent, limit: 20)
  end

  def show
    @suggestion = Suggestion.find(params[:id])
  end

  def update
    @suggestion = Suggestion.find(params[:id])
    if @suggestion.update(suggestion_params)
      redirect_to admin_suggestion_path(@suggestion),
                  notice: "Status updated successfully."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def suggestion_params
    params.require(:suggestion).permit(:status)
  end
end
```

---

## 8. Security Design

### 8.1 CSRF Protection
- Rails default `protect_from_forgery with: :exception` is enabled
- `authenticity_token` is automatically embedded in forms via `form_with`

### 8.2 Admin Authentication

| Item | Approach |
|---|---|
| Auth mechanism | `has_secure_password` (bcrypt) |
| Session storage | Rails CookieStore (AES-256-GCM encrypted) |
| Session key | `session[:admin_id]` stores the Admin's `id` |
| Logout | `session.delete(:admin_id)` |
| Auth guard | `Admin::BaseController#require_admin` applied to all admin pages |
| Minimum password length | 8 characters (enforced by model validation) |
| Error message | "Invalid email or password." (does not reveal which field was wrong) |

### 8.3 Admin Session Expiry

Sessions expire after **8 hours of inactivity**. Implemented entirely within `Admin::BaseController` using the existing CookieStore — no DB changes or additional gems required.

**Mechanism**: store `session[:admin_last_active_at]` (a Unix timestamp) on every authenticated request. On each request, check whether it is more than 8 hours old; if so, clear the session and redirect to the login page.

```ruby
# app/controllers/admin/base_controller.rb
SESSION_TIMEOUT = 8.hours

def require_admin
  unless session[:admin_id]
    redirect_to admin_login_path and return
  end

  last_active = session[:admin_last_active_at]
  if last_active.nil? || Time.at(last_active) < SESSION_TIMEOUT.ago
    reset_session
    redirect_to admin_login_path,
                alert: "Your session has expired. Please log in again."
    return
  end

  session[:admin_last_active_at] = Time.current.to_i
end
```

**Rules**
- The 8-hour clock resets on every authenticated request (inactivity-based, not login-time-based)
- On expiry: session is cleared with `reset_session`, admin is redirected to A-01 with a message
- No forced expiry from login time (24 h hard limit is out of v1 scope)

### 8.4 Input Sanitization
- ERB's `<%= %>` HTML-escapes all output by default
- `html_safe` / `raw` are not used anywhere
- All controller params go through `params.require().permit()` (Strong Parameters)

---

## 9. Error Handling

| Situation | HTTP Status | Handling |
|---|---|---|
| Suggestion form validation failure | 422 | Re-render P-01 with error messages; preserve input |
| Admin login failure | 200 (re-render) | Show flash "Invalid email or password." |
| Suggestion not found (bad ID) | 404 | Rails default 404 page |
| Unauthenticated admin access | 302 | Redirect to `/admin/login` |
| Invalid status value on update | 422 | Treat as validation error; re-render A-03 |
| Server error | 500 | Rails default 500 page |

- Development: `config.consider_all_requests_local = true` (detailed error pages)
- Production-equivalent: `false` (generic error pages shown to users)

---

## 10. Infrastructure Design (Docker Compose)

### 10.1 docker-compose.yml

```yaml
services:
  app:
    build: .
    ports:
      - "3000:3000"
    env_file: .env
    environment:
      DATABASE_URL: postgres://postgres:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
      SECRET_KEY_BASE: ${SECRET_KEY_BASE}
      RAILS_ENV: ${RAILS_ENV:-development}
    depends_on:
      db:
        condition: service_healthy
    volumes:
      - .:/app

  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
```

### 10.2 Dockerfile

Uses the standalone Tailwind CSS binary bundled with the `tailwindcss-rails` gem — **no Node.js or npm required**.

```dockerfile
FROM ruby:3.3-slim

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential libpq-dev curl && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

RUN bundle exec rails assets:precompile

EXPOSE 3000
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
```

### 10.3 .env.example

```dotenv
POSTGRES_PASSWORD=changeme
POSTGRES_DB=miniimpbox_development
SECRET_KEY_BASE=replace_with_output_of_rails_secret
RAILS_ENV=development
```

- `.env` is listed in `.gitignore` and never committed
- `SECRET_KEY_BASE` is generated with `rails secret`

### 10.4 Seed — Initial Admin Account

The `seeds.rb` reads credentials from environment variables so no secrets are hardcoded in source files.

```ruby
# db/seeds.rb
Admin.find_or_create_by!(email: ENV.fetch("SEED_ADMIN_EMAIL")) do |admin|
  admin.password              = ENV.fetch("SEED_ADMIN_PASSWORD")
  admin.password_confirmation = ENV.fetch("SEED_ADMIN_PASSWORD")
end
```

Add to `.env` (and `.env.example`):

```dotenv
SEED_ADMIN_EMAIL=admin@example.com
SEED_ADMIN_PASSWORD=changeme_on_first_login
```

### 10.5 Local Setup

```sh
cp .env.example .env        # Fill in values (especially SECRET_KEY_BASE)
docker compose build
docker compose up -d
docker compose exec app rails db:create db:migrate db:seed
# General user form → http://localhost:3000
# Admin panel       → http://localhost:3000/admin/login
```

---

## 11. Key Dependencies (Gems)

| Gem | Version (approx.) | Purpose |
|---|---|---|
| rails | ~> 8.0 | Framework |
| pg | ~> 1.5 | PostgreSQL adapter |
| pagy | ~> 9.0 | Pagination |
| tailwindcss-rails | ~> 3.0 | Tailwind CSS (standalone binary; no Node needed) |
| bcrypt | ~> 3.1 | `has_secure_password` |
| puma | ~> 6.0 | Web server |

---

## 12. Resolved Design Decisions

All open items are resolved. No further decisions required before implementation.

| # | Item | Decision |
|---|---|---|
| 12.1 | Admin session expiry | **8-hour inactivity timeout** (Option B). Implemented via `session[:admin_last_active_at]` in `Admin::BaseController`. See §8.3. |
| 12.2 | Initial admin password policy | **Operational rule only** (Option A). Seed reads password from `SEED_ADMIN_PASSWORD` env var; no forced-change screen. Admin must change the password manually after first login. |

---

## 13. Next Steps

1. Sign off on this design (v1.2) — no open items remain
2. Set up the development environment; confirm Docker Compose starts cleanly
3. Implement DB migrations and seed
4. Implement features (suggestion form → admin panel)
5. Functional testing
6. (Post-v1) Nginx, HTTPS, VPS setup
