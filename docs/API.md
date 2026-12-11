# ComfyGo API reference

- **Base URL:** `http://127.0.0.1:8000/api`
- **Format:** JSON, camelCase field names
- **Auth:** `Authorization: Bearer <token>` on every endpoint except
  `/auth/register`, `/auth/login`, `/destinations*` and `/health`
- **Interactive docs:** `http://127.0.0.1:8000/docs`

Errors always look like:

```json
{ "detail": "That password doesn't match. Please try again." }
```

| Status | Meaning |
| --- | --- |
| `400` | Request rule failed (wrong password, end date before start date) |
| `401` | Missing/expired token, or wrong login password |
| `404` | Resource not found (or not owned by the caller) |
| `409` | Duplicate email, trip id or activity id |
| `422` | Validation failed (Pydantic) |

---

## Health

```http
GET /api/health
```

```json
{ "status": "ok" }
```

---

## Auth

### Register

```http
POST /api/auth/register
Content-Type: application/json

{
  "name": "Alex Morgan",
  "email": "alex@example.com",
  "password": "travel2026"
}
```

`201 Created`

```json
{
  "token": "<jwt>",
  "user": {
    "id": "user_990f445628894a7c",
    "name": "Alex Morgan",
    "email": "alex@example.com",
    "bio": "",
    "createdAt": "2026-12-10T10:30:00"
  }
}
```

Rules: name 1–80 chars, valid email, password at least 8 characters. Email is
normalised to lowercase. Duplicate email → `409`.

### Login

```http
POST /api/auth/login
Content-Type: application/json

{ "email": "alex@example.com", "password": "travel2026" }
```

`200 OK` with the same shape as register. Unknown email → `404`; wrong
password → `401`.

### Current user

```http
GET /api/auth/me
Authorization: Bearer <token>
```

### Update profile

```http
PATCH /api/auth/me
Authorization: Bearer <token>
Content-Type: application/json

{ "name": "Alex M", "bio": "Slow travel, long lunches." }
```

`bio` is optional and capped at 200 characters.

### Change password

```http
POST /api/auth/change-password
Authorization: Bearer <token>
Content-Type: application/json

{
  "currentPassword": "travel2026",
  "newPassword": "autumn2026"
}
```

`200 OK` → `{ "message": "Password updated." }`. Wrong current password → `400`.
Existing sessions keep working until they expire.

---

## Destinations

### List / search

```http
GET /api/destinations?q=kyoto&category=All
```

Both query parameters are optional. `q` matches name, country, region,
category, summary and tags. `category=All` (default) skips category filtering.
Results are ordered by rating.

```json
[
  {
    "id": "kyoto",
    "name": "Kyoto",
    "country": "Japan",
    "region": "East Asia",
    "category": "Culture",
    "summary": "Quiet gardens, wooden lanes and centuries of craft.",
    "description": "Kyoto rewards early risers...",
    "highlights": ["Fushimi Inari shrine walk"],
    "tags": ["Temples", "Food", "Gardens", "History"],
    "rating": 4.7,
    "reviews": 2143,
    "bestSeason": "March – May, October – November",
    "priceLevel": 2,
    "gradientIndex": 4,
    "icon": "temple_buddhist",
    "latitude": 35.0116,
    "longitude": 135.7681,
    "nearby": [
      {
        "name": "Fushimi Inari Taisha",
        "category": "Culture",
        "distanceKm": 5,
        "latitude": 34.9671,
        "longitude": 135.7727,
        "summary": "Thousands of vermilion torii gates up Mount Inari"
      }
    ],
    "guides": {
      "transport": ["Arrive by Shinkansen at Kyoto Station."],
      "hotels": ["Machiya townhouse stays in Gion."],
      "food": ["Kaiseki dinner in Pontocho alley"]
    }
  }
]
```

`icon` is a logical name; the Flutter app maps it to a Material icon.
`nearby` lists day-trip attractions with their own coordinates, and `guides`
holds the transport, hotel and food suggestions shown on the details screen.

### One destination

```http
GET /api/destinations/kyoto
```

---

## Trips

Trip objects include their activities:

```json
{
  "id": "trip_demo1",
  "title": "Kyoto in autumn",
  "destinationId": "kyoto",
  "destinationName": "Kyoto",
  "destinationCountry": "Japan",
  "startDate": "2026-11-01T00:00:00",
  "endDate": "2026-11-07T00:00:00",
  "createdAt": "2026-10-01T10:00:00",
  "notes": "Slow mornings.",
  "gradientIndex": 4,
  "status": "planned",
  "checklist": [
    { "id": "check_demo1", "title": "Passport", "done": true }
  ],
  "journal": [
    {
      "id": "journal_demo1",
      "date": "2026-11-02T00:00:00",
      "title": "First morning in Gion",
      "body": "Woke early and had the lanes almost to ourselves."
    }
  ],
  "activities": []
}
```

`status` is one of `planned`, `travelling` or `completed`.

### List trips

```http
GET /api/trips
Authorization: Bearer <token>
```

### Create trip

```http
POST /api/trips
Authorization: Bearer <token>
Content-Type: application/json

{
  "id": "trip_demo1",
  "title": "Kyoto in autumn",
  "destinationId": "kyoto",
  "destinationName": "Kyoto",
  "destinationCountry": "Japan",
  "startDate": "2026-11-01T00:00:00",
  "endDate": "2026-11-07T00:00:00",
  "notes": "Slow mornings.",
  "gradientIndex": 4
}
```

`id` is optional (a UUID is generated when omitted). `createdAt` is server-set.
`endDate` must not be before `startDate`, otherwise `400`.

### Read / update / delete a trip

```http
GET    /api/trips/{trip_id}
PATCH  /api/trips/{trip_id}
DELETE /api/trips/{trip_id}
```

`PATCH` accepts any subset of: `title`, `destinationId`, `destinationName`,
`destinationCountry`, `startDate`, `endDate`, `notes`, `gradientIndex`,
`status`, `checklist`, `journal`. Both `checklist` and `journal` are replaced
wholesale; the server generates ids for new items and entries.
`DELETE` returns `204` and cascades to activities and expenses.

### Generate an itinerary

```http
POST /api/trips/{trip_id}/itinerary
Authorization: Bearer <token>
```

Fills a trip that has no activities yet with one activity per trip day, drawn
from its destination's highlights. Returns the updated trip. Responds `409` if
the trip already has activities and `400` if the destination is unknown.

A user can never read or modify another user's trip — those look like `404`.

### Activities

```http
POST   /api/trips/{trip_id}/activities
PATCH  /api/trips/{trip_id}/activities/{activity_id}
DELETE /api/trips/{trip_id}/activities/{activity_id}
```

```json
{
  "id": "activity_demo1",
  "title": "Fushimi Inari at dawn",
  "date": "2026-11-02T00:00:00",
  "location": "Fushimi",
  "category": "Sightseeing",
  "time": "07:30",
  "notes": "Go early."
}
```

`id` is optional on create. `time` is `"HH:MM"` or `null`. Both create and
update take the full activity payload and return the saved activity.

---

## Expenses

```http
GET    /api/expenses
POST   /api/expenses
PATCH  /api/expenses/{expense_id}
DELETE /api/expenses/{expense_id}
```

```json
{
  "id": "expense_demo1",
  "tripId": "trip_demo1",
  "title": "Tea ceremony",
  "amount": 45.0,
  "date": "2026-11-03T00:00:00",
  "category": "Activities",
  "notes": ""
}
```

`amount` must be `>= 0`. Expenses are only accepted for trips the caller owns.

---

## Favourites

```http
GET    /api/favorites
PUT    /api/favorites/{destination_id}
DELETE /api/favorites/{destination_id}
```

All three return:

```json
{ "destinationIds": ["kyoto", "bali"] }
```

`PUT` is idempotent. Unknown destinations → `404`.

---

## Auth/token notes

- Tokens are HS256 JWTs signed with `COMFYGO_JWT_SECRET`.
- Expiry defaults to 30 days (`COMFYGO_TOKEN_TTL_DAYS`).
- Expired/invalid tokens produce `401`; the app then asks the traveler to sign
  in again.
- Passwords are hashed with PBKDF2-HMAC-SHA256 (210,000 iterations, random
  salt) and never returned by the API.
