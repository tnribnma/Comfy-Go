# Screenshots

Screenshots are captured from a running app; they are not generated or checked
into this repository. Use the steps below to produce the set for the report or
presentation.

## Setup

1. Start the backend:

   ```bash
   cd backend
   source .venv/bin/activate
   uvicorn app.main:app --host 0.0.0.0 --port 8000
   ```

2. Start the app on a simulator, emulator, desktop target or Chrome:

   ```bash
   flutter run -d chrome          # or: flutter run -d <device-id>
   ```

   For a physical device add:
   `--dart-define=API_BASE_URL=http://<computer-ip>:8000`.

3. Sign in and add demo content so the screens are not empty:
   - save 2–3 destinations;
   - create one upcoming trip with 4–5 activities across two days;
   - add 3 expenses.

## Suggested shots

| File name | Screen | What to show |
| --- | --- | --- |
| `01-splash.png` | Splash | Brand mark and tagline |
| `02-login.png` | Login | Clean form and primary button |
| `03-register.png` | Registration | Validation-friendly form |
| `04-explore.png` | Explore | Greeting, search, chips, featured row |
| `05-search.png` | Search | Keyword results with category chip |
| `06-destination.png` | Destination details | Hero gradient, rating, highlights, save toggle |
| `07-trips.png` | Trips | Upcoming filter with a trip card |
| `08-trip-form.png` | New trip | Filled destination and date range |
| `09-trip-details.png` | Trip details | Itinerary grouped by day + expense total |
| `10-activity-form.png` | Add activity | Category chips and day/time pickers |
| `11-profile.png` | Profile | Avatar, stats, account list |
| `12-settings-dark.png` | Settings | Dark mode enabled |

## Tips

- Use a portrait phone frame around 390 × 844 logical pixels for phone shots.
- Keep the status bar clean; hide debug banners (already disabled).
- Capture both a light and a dark shot of one screen to show theming.
- On Linux without a display, use an Android emulator or `flutter run -d web-server`
  plus a browser to capture from.
- Store images at `docs/screenshots/` with the names above, then reference them
  from `README.md` and the presentation.
