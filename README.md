# Mini Improvement Box v1

A lightweight internal web app for collecting and managing improvement proposals.

- **General users** submit improvement ideas via a public form (no login required)
- **Admins** review submissions and update their status through a protected dashboard

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Ruby 3.3.11 |
| Framework | Rails 8.1.3 |
| Database | PostgreSQL 16 |
| CSS | Tailwind CSS v4 (via tailwindcss-rails gem, no Node.js required) |
| Auth | `has_secure_password` (bcrypt), session-based |
| Pagination | Pagy |
| Runtime | Docker + Docker Compose |

---

## Getting Started

### Prerequisites

- Docker and Docker Compose

### 1. Clone and configure

```sh
git clone <repository-url>
cd MiniImpBox_Claude_NP
cp .env.example .env
```

Edit `.env` and set secure values:

```
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=miniimpbox_development
SECRET_KEY_BASE=<output of: openssl rand -hex 64>
RAILS_ENV=development

SEED_ADMIN_EMAIL=admin@yourcompany.com
SEED_ADMIN_PASSWORD=<strong-password>
```

### 2. Build and start

```sh
docker compose build
docker compose up -d
```

Tailwind CSS is compiled automatically at container startup.

### 3. Set up the database

```sh
docker compose exec app rails db:create db:migrate db:seed
```

`db:seed` creates the admin account using `SEED_ADMIN_EMAIL` and `SEED_ADMIN_PASSWORD` from `.env`.

### 4. Open the app

| URL | Description |
|---|---|
| http://localhost:3000/ | Suggestion submission form (public) |
| http://localhost:3000/admin/login | Admin login |

---

## Admin Accounts

Admin accounts are created only via `db/seeds.rb`. There is no self-registration UI.

To add another admin, update `.env` with the new credentials and re-run:

```sh
docker compose exec app rails db:seed
```

`find_or_create_by!` ensures existing accounts are not duplicated.

**Session policy**: admin sessions expire after **8 hours of inactivity**.

---

## Suggestion Statuses

| Status | Meaning |
|---|---|
| `new` | Just submitted (default) |
| `reviewing` | Under consideration |
| `planned` | Scheduled for implementation |
| `done` | Implemented |
| `declined` | Will not be implemented |

---

## Stopping and Restarting

```sh
# Stop
docker compose down

# Start again (data is preserved in the postgres_data volume)
docker compose up -d
```

To wipe all data including the database:

```sh
docker compose down -v
```

---

## Project Structure

```
app/
  controllers/
    suggestions_controller.rb        # Public suggestion form
    admin/
      base_controller.rb             # Auth + session timeout
      sessions_controller.rb         # Admin login / logout
      suggestions_controller.rb      # Admin suggestion management
  models/
    suggestion.rb
    admin.rb
  views/
    suggestions/                     # new.html.erb (P-01), complete.html.erb (P-02)
    admin/suggestions/               # index.html.erb (A-02), show.html.erb (A-03)
    admin/sessions/                  # new.html.erb (A-01)
    layouts/
      application.html.erb           # General user layout
      admin.html.erb                 # Admin layout
db/
  migrate/
  seeds.rb
docs/
  requirements_v1.md
  basic_design_v1.md
  roadmap_v1.md
```

---

## Notes

- `.env` is excluded from version control (see `.gitignore`). Never commit it.
- This setup is for **local / internal use only**. Add Nginx + HTTPS before any external access.
- VPS/cloud deployment and backup procedures are out of scope for v1.
