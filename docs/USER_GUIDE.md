# ComfyGo user guide

ComfyGo is a travel planner for people who like their trips unhurried. This
guide walks through everything a traveler can do, in the order they usually do
it.

---

## 1. Create an account

1. Open the app. The splash screen checks for an existing session.
2. On the welcome screen, tap **Create an account**.
3. Enter your full name, email and a password with at least 8 characters,
   including a letter and a number.
4. Repeat the password and tap **Create account**.

You are signed in immediately and land on **Explore**. Your session is
remembered the next time you open the app.

> Already have an account? Use **Sign in** with the same email and password.

---

## 2. Explore destinations

The Explore tab shows:

- a time-aware greeting and your initials;
- a search bar;
- category chips (Beach, Mountain, City, Culture, Nature, Adventure);
- **Popular right now**, a swipeable row of featured places;
- **All destinations**, the full catalog.

Tap any card to see the destination details: rating, price level, best season,
a description, highlights and tags. Use the heart to save a place for later.

### Map and nearby attractions

Every destination profile has a **Location & nearby** section. Pan and zoom the
map, or tap a marker or a row in the list to centre the map on a nearby
attraction; its distance and category are shown alongside. Map tiles load from
OpenStreetMap, so this section needs an internet connection.

### Practical guides

Below the highlights, **Practical guides** covers **Getting there & around**,
**Where to stay** and **What to eat** for that destination — booking notes,
neighbourhoods to base yourself in and dishes worth seeking out.

### Search

Tap the search bar to open the full search screen. Type a city, country, region
or vibe — matching is instant and runs across names, countries, regions,
categories, summaries and tags. Combine with a category chip to narrow results.
If nothing matches, tap **Reset filters**.

---

## 3. Save places

Tap the heart icon on any destination card or details page. Saved places are
stored on your account and appear under **Profile → Saved places**.

If the server rejects the change, the heart returns to its previous state and a
message explains what happened.

---

## 4. Plan a trip

1. Open the **Trips** tab.
2. Tap the **+** button (tooltip: "Create a trip").
3. Give the trip a name.
4. Tap **Destination** and pick a place from the searchable sheet.
5. Tap **Travel dates** and choose a start and end date.
6. Optionally add notes (flight times, travel companions, must-dos).
7. Tap **Create trip**.

The form validates as you go: a missing name, destination or date range is
reported inline before anything is saved.

Trips are grouped into **Upcoming** and **Past**. Use the card menu to edit or
delete a trip. Deleting a trip also removes its itinerary and expenses; a
confirmation dialog warns you first.

---

## 5. Build the itinerary

Open a trip. If it has no plans yet, tap **Generate itinerary** to fill one
activity per day from the destination's highlights — then customise them.

To add your own, tap **Add activity** (or **Add** next to Itinerary).

- Give the activity a title.
- Pick a category: Sightseeing, Food, Adventure, Culture, Transport, Stay or
  Shopping.
- Choose a day (limited to the trip's dates) and optionally a time.
- Add a location and notes if useful.

Activities are grouped by day with a **Day 1**, **Day 2** header. Use the
activity menu to edit or remove one.

When you set off, tap **Start travelling**; when you are back, tap
**Complete trip** to mark it finished.

---

## 6. Budget, checklist and travel journal

On the trip details screen, the **Budget & expenses** section shows a running
total. Tap **Add** next to it, then enter:

- what it was for,
- the amount,
- a category (Food, Transport, Stay, Activities, Shopping, Other),
- the date and optional notes.

Use the menu on an expense to edit or delete it. Totals update immediately.

Below the budget, the **Checklist** section keeps packing essentials per trip.
Tap **Add**, type an item, then tick it off as you pack.

At the bottom of the trip, the **Travel journal** section keeps dated entries.
Tap **Add**, give the entry a title, pick the day it belongs to and write as
much or as little as you like. Entries are listed newest first; use the menu on
an entry to edit or delete it.

---

## 7. Your profile

The **Profile** tab shows your avatar initials, name, email, bio, and stats for
trips, upcoming trips and days planned.

From here you can:

- **Edit profile** — change your name and bio (email is fixed).
- **Change password** — enter your current password and a new one.
- **Saved places** — revisit the destinations you hearted.
- **Help & support** — quick guidance.
- **Sign out**.

---

## 8. Settings

- **Dark mode** — switch between the light and dark themes (remembered on the
  device).
- **Trip reminders** — a preference switch for future reminder support.
- **Account** — edit profile, change password, view sign-in email, sign out.
- **About / Privacy / Help** — how ComfyGo works and where data lives.

---

## Troubleshooting

| Message | What to do |
| --- | --- |
| "Can't reach the ComfyGo server…" | Start the backend (`uvicorn app.main:app --port 8000`) and check the app's API URL |
| "Your session has expired…" | Sign in again; tokens last 30 days by default |
| "This email already exists" | Sign in instead, or use another email |
| "That password doesn't match" | Check the password, or use **Forgot password?** for guidance |
| Empty Explore screen with a retry button | The catalog request failed; tap **Try again** |
| Physical phone cannot connect | Run the API with `--host 0.0.0.0` and pass `--dart-define=API_BASE_URL=http://<computer-ip>:8000` |

## Data & privacy

Your account, trips, itinerary items, expenses, journal entries and saved
places are stored in the ComfyGo backend database. Nothing is shared with third
parties. Theme and session preferences are stored on the device. Map tiles are
requested from OpenStreetMap as you pan around a destination map.
