from __future__ import annotations

import json
from contextlib import contextmanager
from typing import Any, Iterator

import psycopg
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

from .config import DATABASE_URL, DB_POOL_SIZE, DESTINATION_SEED_PATH

Row = dict[str, Any]
Connection = psycopg.Connection

SCHEMA = """
CREATE TABLE IF NOT EXISTS users (
    id            TEXT PRIMARY KEY,
    name          TEXT NOT NULL,
    email         TEXT NOT NULL UNIQUE,
    bio           TEXT NOT NULL DEFAULT '',
    password_hash TEXT NOT NULL,
    created_at    TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS destinations (
    id             TEXT PRIMARY KEY,
    name           TEXT NOT NULL,
    country        TEXT NOT NULL,
    region         TEXT NOT NULL,
    category       TEXT NOT NULL,
    summary        TEXT NOT NULL,
    description    TEXT NOT NULL,
    highlights     TEXT NOT NULL,
    tags           TEXT NOT NULL,
    rating         DOUBLE PRECISION NOT NULL,
    reviews        INTEGER NOT NULL,
    best_season    TEXT NOT NULL,
    price_level    INTEGER NOT NULL,
    gradient_index INTEGER NOT NULL,
    icon           TEXT NOT NULL,
    latitude       DOUBLE PRECISION NOT NULL DEFAULT 0,
    longitude      DOUBLE PRECISION NOT NULL DEFAULT 0,
    photo          TEXT NOT NULL DEFAULT '',
    budget         TEXT NOT NULL DEFAULT '{}'
);

ALTER TABLE destinations ADD COLUMN IF NOT EXISTS latitude DOUBLE PRECISION NOT NULL DEFAULT 0;
ALTER TABLE destinations ADD COLUMN IF NOT EXISTS longitude DOUBLE PRECISION NOT NULL DEFAULT 0;
ALTER TABLE destinations ADD COLUMN IF NOT EXISTS photo TEXT NOT NULL DEFAULT '';
ALTER TABLE destinations ADD COLUMN IF NOT EXISTS budget TEXT NOT NULL DEFAULT '{}';

CREATE TABLE IF NOT EXISTS attractions (
    id             TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    name           TEXT NOT NULL,
    category       TEXT NOT NULL DEFAULT 'Sightseeing',
    distance_km    DOUBLE PRECISION NOT NULL DEFAULT 0,
    latitude       DOUBLE PRECISION NOT NULL DEFAULT 0,
    longitude      DOUBLE PRECISION NOT NULL DEFAULT 0,
    summary        TEXT NOT NULL DEFAULT '',
    position       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_attractions_destination ON attractions(destination_id);

CREATE TABLE IF NOT EXISTS restaurants (
    id             TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    name           TEXT NOT NULL,
    cuisine        TEXT NOT NULL DEFAULT 'Bangladeshi',
    signature_dish TEXT NOT NULL DEFAULT '',
    avg_cost       DOUBLE PRECISION NOT NULL DEFAULT 0,
    rating         DOUBLE PRECISION NOT NULL DEFAULT 0,
    summary        TEXT NOT NULL DEFAULT '',
    position       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_restaurants_destination ON restaurants(destination_id);

CREATE TABLE IF NOT EXISTS accommodations (
    id              TEXT PRIMARY KEY,
    destination_id  TEXT NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    name            TEXT NOT NULL,
    type            TEXT NOT NULL DEFAULT 'Hotel',
    price_per_night DOUBLE PRECISION NOT NULL DEFAULT 0,
    rating          DOUBLE PRECISION NOT NULL DEFAULT 0,
    summary         TEXT NOT NULL DEFAULT '',
    position        INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_accommodations_destination ON accommodations(destination_id);

CREATE TABLE IF NOT EXISTS transport_options (
    id             TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    mode           TEXT NOT NULL,
    origin         TEXT NOT NULL DEFAULT 'Dhaka',
    duration_hours DOUBLE PRECISION NOT NULL DEFAULT 0,
    cost           DOUBLE PRECISION NOT NULL DEFAULT 0,
    best_for       TEXT NOT NULL DEFAULT '',
    note           TEXT NOT NULL DEFAULT '',
    position       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_transport_destination ON transport_options(destination_id);

CREATE TABLE IF NOT EXISTS reviews (
    id             TEXT PRIMARY KEY,
    destination_id TEXT NOT NULL REFERENCES destinations(id) ON DELETE CASCADE,
    user_id        TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating         INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    body           TEXT NOT NULL DEFAULT '',
    created_at     TEXT NOT NULL,
    UNIQUE (destination_id, user_id)
);
CREATE INDEX IF NOT EXISTS idx_reviews_destination ON reviews(destination_id);

CREATE TABLE IF NOT EXISTS trips (
    id                  TEXT PRIMARY KEY,
    user_id             TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title               TEXT NOT NULL,
    destination_id      TEXT NOT NULL DEFAULT '',
    destination_name    TEXT NOT NULL DEFAULT '',
    destination_country TEXT NOT NULL DEFAULT '',
    start_date          TEXT NOT NULL,
    end_date            TEXT NOT NULL,
    created_at          TEXT NOT NULL,
    notes               TEXT NOT NULL DEFAULT '',
    gradient_index      INTEGER NOT NULL DEFAULT 0,
    status              TEXT NOT NULL DEFAULT 'planned',
    checklist           TEXT NOT NULL DEFAULT '[]',
    journal             TEXT NOT NULL DEFAULT '[]'
);
CREATE INDEX IF NOT EXISTS idx_trips_user ON trips(user_id);

ALTER TABLE trips ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'planned';
ALTER TABLE trips ADD COLUMN IF NOT EXISTS checklist TEXT NOT NULL DEFAULT '[]';
ALTER TABLE trips ADD COLUMN IF NOT EXISTS journal TEXT NOT NULL DEFAULT '[]';

CREATE TABLE IF NOT EXISTS activities (
    id       TEXT PRIMARY KEY,
    trip_id  TEXT NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    title    TEXT NOT NULL,
    date     TEXT NOT NULL,
    location TEXT NOT NULL DEFAULT '',
    category TEXT NOT NULL DEFAULT 'Sightseeing',
    time     TEXT,
    notes    TEXT NOT NULL DEFAULT '',
    position INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_activities_trip ON activities(trip_id);

CREATE TABLE IF NOT EXISTS expenses (
    id       TEXT PRIMARY KEY,
    user_id  TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    trip_id  TEXT NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
    title    TEXT NOT NULL,
    amount   DOUBLE PRECISION NOT NULL,
    date     TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT 'Other',
    notes    TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS idx_expenses_user ON expenses(user_id);

CREATE TABLE IF NOT EXISTS favorites (
    user_id        TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destination_id TEXT NOT NULL,
    created_at     TEXT NOT NULL,
    PRIMARY KEY (user_id, destination_id)
);
"""

TABLES = (
    "reviews",
    "transport_options",
    "accommodations",
    "restaurants",
    "attractions",
    "favorites",
    "expenses",
    "activities",
    "trips",
    "destinations",
    "users",
)

TRIP_STATUSES = ("planned", "travelling", "completed")

_pool: ConnectionPool | None = None


def get_pool() -> ConnectionPool:
    """Return the shared connection pool, opening it on first use."""
    global _pool
    if _pool is None:
        pool = ConnectionPool(
            DATABASE_URL,
            min_size=1,
            max_size=max(DB_POOL_SIZE, 1),
            kwargs={"row_factory": dict_row},
            open=False,
        )
        pool.open(wait=True, timeout=10)
        _pool = pool
    return _pool


def close_pool() -> None:
    """Close the shared pool (called on application shutdown)."""
    global _pool
    if _pool is not None:
        _pool.close()
        _pool = None


@contextmanager
def session() -> Iterator[Connection]:
    """Borrow a pooled connection and run the block in one transaction."""
    with get_pool().connection() as connection:
        yield connection


def init_db(seed: bool = True) -> None:
    with session() as db:
        db.execute(SCHEMA)
    if seed:
        seed_destinations()


def drop_all_tables() -> None:
    """Remove every table; used by the test suite before a fresh run."""
    with session() as db:
        db.execute(f"DROP TABLE IF EXISTS {', '.join(TABLES)} CASCADE")


def _detail_rows(catalog: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    """Flatten the nested catalog into rows for the detail tables."""
    tables: dict[str, list[dict[str, Any]]] = {
        "attractions": [],
        "restaurants": [],
        "accommodations": [],
        "transport_options": [],
    }

    for destination in catalog:
        did = destination["id"]

        for position, item in enumerate(destination.get("attractions", [])):
            tables["attractions"].append(
                {
                    "id": f"{did}:attraction:{position}",
                    "destination_id": did,
                    "name": item["name"],
                    "category": item.get("category", "Sightseeing"),
                    "distance_km": float(item.get("distanceKm", 0)),
                    "latitude": float(item.get("latitude", 0)),
                    "longitude": float(item.get("longitude", 0)),
                    "summary": item.get("summary", ""),
                    "position": position,
                }
            )

        for position, item in enumerate(destination.get("restaurants", [])):
            tables["restaurants"].append(
                {
                    "id": f"{did}:restaurant:{position}",
                    "destination_id": did,
                    "name": item["name"],
                    "cuisine": item.get("cuisine", "Bangladeshi"),
                    "signature_dish": item.get("dish", ""),
                    "avg_cost": float(item.get("avgCost", 0)),
                    "rating": float(item.get("rating", 0)),
                    "summary": item.get("summary", ""),
                    "position": position,
                }
            )

        for position, item in enumerate(destination.get("accommodations", [])):
            tables["accommodations"].append(
                {
                    "id": f"{did}:stay:{position}",
                    "destination_id": did,
                    "name": item["name"],
                    "type": item.get("type", "Hotel"),
                    "price_per_night": float(item.get("pricePerNight", 0)),
                    "rating": float(item.get("rating", 0)),
                    "summary": item.get("summary", ""),
                    "position": position,
                }
            )

        for position, item in enumerate(destination.get("transport", [])):
            tables["transport_options"].append(
                {
                    "id": f"{did}:transport:{position}",
                    "destination_id": did,
                    "mode": item["mode"],
                    "origin": item.get("origin", "Dhaka"),
                    "duration_hours": float(item.get("durationHours", 0)),
                    "cost": float(item.get("cost", 0)),
                    "best_for": item.get("bestFor", ""),
                    "note": item.get("note", ""),
                    "position": position,
                }
            )

    return tables


def seed_destinations() -> None:
    """Replace the bundled destination catalog and its detail rows."""
    if not DESTINATION_SEED_PATH.exists():
        return

    catalog: list[dict[str, Any]] = json.loads(
        DESTINATION_SEED_PATH.read_text(encoding="utf-8")
    )
    ids = [destination["id"] for destination in catalog]

    with session() as db, db.cursor() as cursor:
        cursor.execute(
            "DELETE FROM destinations WHERE NOT (id = ANY(%s))", (ids,)
        )

        cursor.executemany(
            """
            INSERT INTO destinations (
                id, name, country, region, category, summary, description,
                highlights, tags, rating, reviews, best_season, price_level,
                gradient_index, icon, latitude, longitude, photo, budget
            ) VALUES (
                %(id)s, %(name)s, %(country)s, %(region)s, %(category)s,
                %(summary)s, %(description)s, %(highlights)s, %(tags)s,
                %(rating)s, %(reviews)s, %(bestSeason)s, %(priceLevel)s,
                %(gradientIndex)s, %(icon)s, %(latitude)s, %(longitude)s,
                %(photo)s, %(budget)s
            )
            ON CONFLICT (id) DO UPDATE SET
                name = excluded.name,
                country = excluded.country,
                region = excluded.region,
                category = excluded.category,
                summary = excluded.summary,
                description = excluded.description,
                highlights = excluded.highlights,
                tags = excluded.tags,
                rating = excluded.rating,
                reviews = excluded.reviews,
                best_season = excluded.best_season,
                price_level = excluded.price_level,
                gradient_index = excluded.gradient_index,
                icon = excluded.icon,
                latitude = excluded.latitude,
                longitude = excluded.longitude,
                photo = excluded.photo,
                budget = excluded.budget
            """,
            [
                {
                    **destination,
                    "highlights": json.dumps(destination["highlights"]),
                    "tags": json.dumps(destination["tags"]),
                    "photo": destination.get("photo", ""),
                    "budget": json.dumps(destination.get("budget", {})),
                }
                for destination in catalog
            ],
        )

        details = _detail_rows(catalog)
        inserts = {
            "attractions": """
                INSERT INTO attractions (
                    id, destination_id, name, category, distance_km,
                    latitude, longitude, summary, position
                ) VALUES (
                    %(id)s, %(destination_id)s, %(name)s, %(category)s,
                    %(distance_km)s, %(latitude)s, %(longitude)s,
                    %(summary)s, %(position)s
                )
            """,
            "restaurants": """
                INSERT INTO restaurants (
                    id, destination_id, name, cuisine, signature_dish,
                    avg_cost, rating, summary, position
                ) VALUES (
                    %(id)s, %(destination_id)s, %(name)s, %(cuisine)s,
                    %(signature_dish)s, %(avg_cost)s, %(rating)s,
                    %(summary)s, %(position)s
                )
            """,
            "accommodations": """
                INSERT INTO accommodations (
                    id, destination_id, name, type, price_per_night,
                    rating, summary, position
                ) VALUES (
                    %(id)s, %(destination_id)s, %(name)s, %(type)s,
                    %(price_per_night)s, %(rating)s, %(summary)s, %(position)s
                )
            """,
            "transport_options": """
                INSERT INTO transport_options (
                    id, destination_id, mode, origin, duration_hours,
                    cost, best_for, note, position
                ) VALUES (
                    %(id)s, %(destination_id)s, %(mode)s, %(origin)s,
                    %(duration_hours)s, %(cost)s, %(best_for)s, %(note)s,
                    %(position)s
                )
            """,
        }

        for table, statement in inserts.items():
            cursor.execute(
                f"DELETE FROM {table} WHERE destination_id = ANY(%s)", (ids,)
            )
            if details[table]:
                cursor.executemany(statement, details[table])
