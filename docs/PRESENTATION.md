# ComfyGo — presentation & demo notes

## One-line pitch

ComfyGo is a calm travel planner that turns a destination shortlist into a
day-by-day itinerary, with expenses and saved places kept in one account.

## Problem

Trip planning is scattered: places live in screenshots, plans in notes apps,
budgets in spreadsheets. ComfyGo keeps the whole trip — place, dates, daily
plans, spend — in one quiet interface.

## What was built, by phase

| Phase | Delivered |
| --- | --- |
| 1 — Setup & UI foundation (Oct 2026) | Flutter project, Material 3 design system, routes, reusable widgets, Splash/Login/Register/Home/Profile/Settings |
| 2 — Core features & data (Nov 2026) | Accounts, destinations, trips, itinerary, expenses, favourites, validation, models, Provider state, FastAPI + PostgreSQL API |
| 3 — Polish, docs & finalisation (Dec 2026) | Loading/error/retry states, network feedback, password change, copy and consistency pass, API docs, user guide |

## Architecture talking points

- **Two clear halves:** Flutter renders and holds UI state; FastAPI owns
  persistence and rules.
- **One HTTP door:** `ApiClient` centralises base URL, token, timeouts and
  error translation — screens never build URLs.
- **Server-side authorisation:** every trip/activity/expense/favourite query is
  filtered by `user_id`; cross-account access returns `404`.
- **Security:** PBKDF2-HMAC-SHA256 password hashes with per-password salts;
  HS256 JWTs with configurable expiry.

## Live demo script (7–8 minutes)

1. **Launch** — splash, brand identity. Sign in with an existing account
   (or create one live; it takes a few seconds).
2. **Explore** — switch category chips, open a featured destination, point out
   gradient hero, rating and highlights. Save it with the heart.
3. **Search** — search "kyoto" then reset; demonstrate the empty state.
4. **Create a trip** — Trips → +. First tap **Create trip** with only a name to
   show inline validation, then pick destination and dates and save.
5. **Itinerary** — add two activities on different days; show grouping and the
   optional time picker. Edit one, delete one.
6. **Expenses** — add a couple of expenses and show the running total.
7. **Profile & settings** — show stats, saved places, dark mode toggle, and
   mention change-password.
8. **Backend** — open `http://127.0.0.1:8000/docs` and show the same data via
   `GET /api/trips` (nice proof that it is not local-only).

## Slide outline

1. Title + stack
2. Problem and target traveler
3. Phase timeline and what each phase delivered
4. Architecture diagram (Flutter → API → PostgreSQL)
5. Design system: palette, type, reusable widgets
6. Live demo screenshots (see `docs/screenshots/README.md`)
7. Data model: users, destinations, trips, activities, expenses, favourites
8. Security and validation decisions
9. Limitations and next steps: email reset, PostgreSQL, HTTPS, destination
   admin, offline cache

## Numbers to quote

- 12 seeded destinations, 7 categories.
- 23 REST endpoints across auth, destinations, trips, activities, expenses,
  favourites and health.
- `flutter analyze` clean.
- ~8.1k lines of Dart across 55 files.

## Submission checklist

- [ ] `flutter analyze` clean
- [ ] Backend running and `/docs` reachable
- [ ] Screenshots captured into `docs/screenshots/`
- [ ] README and user guide reviewed
- [ ] Demo account prepared with one upcoming trip, itinerary and expenses
