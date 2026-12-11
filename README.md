# ComfyGo

A calm, comfortable travel planner. Browse destinations, build trips, plan a
day-by-day itinerary, explore destinations on a map, track spending, keep a
travel journal and favourite places — with accounts and data synced to a
FastAPI backend.

**Stack:** Flutter (Dart) frontend · FastAPI (Python) backend · PostgreSQL · JWT auth

---

## Status

All three project phases are complete.

### Phase 1 — Project setup & UI foundation ✅

- Flutter project with `provider`, `shared_preferences`, `intl` and `http`.
- Brand design system: colors, typography, spacing/radius scale, light + dark
  Material 3 themes (`lib/core/theme`).
- Named route table with typed arguments (`lib/core/routes/app_routes.dart`).
- Reusable widgets: buttons, labelled text fields, logo, surfaces, pills,
  section headers, empty states, search bar, destination/trip cards, auth
  scaffold with inline error banner.
- Screens: Splash, Login, Registration, Home shell (Explore / Trips / Profile /
  Settings), Profile, Edit Profile, Settings.

### Phase 2 — Core features & data handling ✅

- Account registration, sign-in, persisted session and editable profile.
- Destination search, category filtering, browsing and details.
- Trip creation, editing and deletion with inline validation.
- Itinerary management: generate a day-by-day plan from the destination's
  highlights, then add / edit / remove activities scoped to trip dates.
- Trip states (planned, travelling, completed) and a per-trip packing checklist.
- Per-trip expense tracking with totals.
- Saved (favourite) destinations per traveler.
- Form validation and friendly, human error messages.
- Data models for user, destination, trip, activity and expense.
- Provider state management for auth, trips, destinations, favourites,
  expenses and settings.
- Backed by a FastAPI + PostgreSQL REST API (see `backend/`).
- Password change, scoped and authorised per account.

### Phase 3 — UI polish, documentation & finalisation ✅

- Loading, error and retry states for every server-backed screen.
- Network failure feedback on save/delete actions; optimistic favourite
  toggles with rollback when the server rejects a change.
- Responsive layouts and consistent spacing/typography across screens,
  light and dark themes, safe-area and keyboard handling.
- Copy updated from "saved on this device" to account-synced language.
- Documentation: API reference, user guide, presentation notes.

---

## Architecture

```
┌────────────────────────────┐        HTTPS / JSON        ┌──────────────────────────┐
│  Flutter app (Dart)        │  ───────────────────────▶  │  FastAPI (Python)        │
│                            │                            │                          │
│  screens ──▶ providers     │  ◀─── JWT access token ──  │  routers ──▶ PostgreSQL  │
│  providers ──▶ services    │                            │  security (PBKDF2+JWT)   │
│  services ──▶ ApiClient    │                            │  data/destinations.json  │
└────────────────────────────┘                            └──────────────────────────┘
```

- `lib/data/services/api_client.dart` is the only place that speaks HTTP. It
  stores the bearer token in `SharedPreferences`, turns transport failures
  into friendly messages and surfaces API `detail` messages.
- Providers hold UI state and call repositories; repositories map JSON to
  models.
- On the backend, routers own HTTP concerns, `db.py` owns the PostgreSQL
  connection pool, schema and seeding, and `security.py` owns password hashing
  and JWTs. Every trip, activity, expense and favourite query is scoped to the
  authenticated user.

---

## Quick start

### 1. Prepare PostgreSQL

The backend needs a running PostgreSQL server and a `comfygo` role/database:

```bash
sudo -u postgres createuser --login --pwprompt comfygo   # password: comfygo
sudo -u postgres createdb --owner=comfygo comfygo
```

Set `COMFYGO_DATABASE_URL` in `backend/.env` to that server. The value shipped
in this checkout is `postgresql://comfygo:comfygo@localhost:5433/comfygo`; use
port `5432` if your PostgreSQL listens on the default port. Any reachable
PostgreSQL works — there is no container setup required.

### 2. Start the backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- API root: <http://127.0.0.1:8000/api>
- Interactive docs: <http://127.0.0.1:8000/docs>
- Tables are created and the 18-destination catalog (including six Bangladesh
  destinations) is seeded on first start.

Optional environment variables (see `backend/.env.example`): copy that file to
`backend/.env` — it is loaded automatically at startup, so no exports needed.

| Variable | Default | Purpose |
| --- | --- | --- |
| `COMFYGO_DATABASE_URL` | `postgresql://comfygo:comfygo@localhost:5432/comfygo` | PostgreSQL connection URL |
| `COMFYGO_DB_POOL_SIZE` | `10` | Maximum pooled database connections |
| `COMFYGO_JWT_SECRET` | dev-only string | **Set a long random value outside local dev** |
| `COMFYGO_TOKEN_TTL_DAYS` | `30` | Access-token lifetime |
| `COMFYGO_CORS_ORIGINS` | `*` | Comma-separated allowed origins |

### 3. Start the Flutter app

```bash
flutter pub get
flutter run
```

`AppConfig` picks the API URL automatically:

| Target | Default API base URL |
| --- | --- |
| Android emulator | `http://10.0.2.2:8000` |
| iOS simulator / desktop / web | `http://127.0.0.1:8000` |

`10.0.2.2` exists **only inside the emulator** — on a real Android phone it is
unroutable, and every request hangs until the client's 15-second timeout (the
"server took too long to respond" error). Pass the computer's LAN address for a
physical device, or use the *ComfyGo (physical phone over Wi-Fi)* launch
configuration in `.vscode/launch.json`:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

Start uvicorn with `--host 0.0.0.0` so the phone can reach it, and make sure the
phone and computer are on the same network.

> Development builds allow cleartext HTTP (`usesCleartextTraffic` on Android and
> `NSAllowsArbitraryLoads` on iOS) so they can reach a local server. Use HTTPS
> and remove those allowances before shipping.

---

## Feature tour

| Area | What you can do |
| --- | --- |
| Accounts | Register, sign in, stay signed in, edit name/bio, change password, sign out |
| Explore | Greeting + avatar, saved places shortcut, category chips, featured carousel, full catalog |
| Search | Keyword search across name/country/region/tags, category filters, reset |
| Destination details | Gradient hero, rating, season, highlights, tags, save toggle, "plan a trip" |
| Maps & nearby | Interactive OpenStreetMap with the destination and nearby attractions; tap a place to centre the map |
| Practical guides | Getting there and around, where to stay and what to eat for every destination |
| Trips | Upcoming/past filters, create/edit/delete, notes, duration stats, start and complete a trip |
| Itinerary | Generate a day-by-day plan, then add/edit/remove activities by day, category icons, optional times, trip-date validation |
| Budget | Per-trip total and itemised expenses, categories, inline editing, delete |
| Checklist | Add, tick off and remove packing items per trip |
| Travel journal | Write dated entries during and after a trip, then edit or delete them |
| Profile | Stats (trips, upcoming, days planned), saved places, help, account actions |
| Settings | Light/dark mode, trip reminder toggle, account info, privacy/help/about |

---

## API at a glance

Base URL: `http://127.0.0.1:8000/api`

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/auth/register` | Create an account, returns token + user |
| `POST` | `/auth/login` | Sign in, returns token + user |
| `GET` | `/auth/me` | Current user |
| `PATCH` | `/auth/me` | Update name and bio |
| `POST` | `/auth/change-password` | Change password with current password |
| `GET` | `/destinations` | Catalog (`?q=` search, `?category=`) |
| `GET` | `/destinations/{id}` | One destination |
| `GET` | `/trips` | All trips with itineraries |
| `POST` | `/trips` | Create a trip |
| `POST` | `/trips/{id}/itinerary` | Generate a day-by-day itinerary |
| `GET` | `/trips/{id}` | Trip details |
| `PATCH` | `/trips/{id}` | Update a trip |
| `DELETE` | `/trips/{id}` | Delete a trip (and its activities/expenses) |
| `POST` | `/trips/{id}/activities` | Add an itinerary activity |
| `PATCH` | `/trips/{id}/activities/{activityId}` | Update an activity |
| `DELETE` | `/trips/{id}/activities/{activityId}` | Remove an activity |
| `GET` | `/expenses` | All expenses for the signed-in user |
| `POST` | `/expenses` | Add an expense |
| `PATCH` | `/expenses/{id}` | Update an expense |
| `DELETE` | `/expenses/{id}` | Delete an expense |
| `GET` | `/favorites` | Saved destination ids |
| `PUT` | `/favorites/{destinationId}` | Save a destination |
| `DELETE` | `/favorites/{destinationId}` | Remove a saved destination |
| `GET` | `/health` | Health check |

Full request/response examples: [`docs/API.md`](docs/API.md).

---

## Project structure

```
lib/
  core/          config (API URL), theme, routes, validators, formatters, feedback
  data/
    models/      user, destination, trip, activity, expense
    services/    ApiClient + auth/destination/trip/expense/favourite repositories
  state/         ChangeNotifier providers
  widgets/       reusable UI components
  screens/       auth, explore, trips, profile, settings
backend/
  app/
    main.py      FastAPI app + CORS + lifespan
    config.py    environment settings
    db.py        PostgreSQL pool, schema + catalog seeding
    security.py  PBKDF2 password hashing + JWT
    schemas.py   Pydantic models (camelCase JSON)
    deps.py      bearer-token dependency
    routers/     auth, destinations, trips, expenses, favorites
  data/          destinations.json (seed catalog)
docs/            API reference, user guide, presentation notes, screenshot guide
```

---

## Documentation

- [API reference](docs/API.md)
- [User guide](docs/USER_GUIDE.md)
- [Presentation & demo notes](docs/PRESENTATION.md)
- [Screenshot guide](docs/screenshots/README.md)

---

## Known limitations / next steps

- Password reset is done from inside the app (change password); there is no
  email-based reset flow yet.
- Tokens are long-lived JWTs without refresh/rotation; fine for a demo, worth
  revisiting for production.
- The schema is created with `CREATE TABLE IF NOT EXISTS` at startup; schema
  changes on an existing production database need a migration tool.
- Destination catalog is read-only and seeded from JSON.
- Map tiles are loaded from OpenStreetMap, so the map needs an internet
  connection; everything else in a destination profile works offline once the
  catalog has loaded.
- Screenshots require running the app on a device/emulator (see the screenshot
  guide); none are committed to this repository.
