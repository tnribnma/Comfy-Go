from __future__ import annotations

import json
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, Query, status

from ..db import Connection, Row, session
from ..deps import get_current_user
from ..schemas import (
    AccommodationOut,
    AttractionOut,
    BudgetOut,
    DestinationOut,
    DivisionOut,
    RestaurantOut,
    ReviewIn,
    ReviewOut,
    TransportOptionOut,
)

router = APIRouter()

DIVISIONS = (
    "Dhaka",
    "Chattogram",
    "Sylhet",
    "Khulna",
    "Barishal",
    "Rajshahi",
    "Rangpur",
    "Mymensingh",
)

DETAIL_QUERIES = {
    "attractions": """
        SELECT destination_id, name, category, distance_km, latitude,
               longitude, summary
        FROM attractions WHERE destination_id = ANY(%s)
        ORDER BY position
    """,
    "restaurants": """
        SELECT destination_id, name, cuisine, signature_dish, avg_cost,
               rating, summary
        FROM restaurants WHERE destination_id = ANY(%s)
        ORDER BY position
    """,
    "accommodations": """
        SELECT destination_id, name, type, price_per_night, rating, summary
        FROM accommodations WHERE destination_id = ANY(%s)
        ORDER BY position
    """,
    "transport_options": """
        SELECT destination_id, mode, origin, duration_hours, cost,
               best_for, note
        FROM transport_options WHERE destination_id = ANY(%s)
        ORDER BY position
    """,
}


def _load_list(raw: str | None) -> list:
    try:
        value = json.loads(raw or "[]")
    except ValueError:
        return []
    return value if isinstance(value, list) else []


def _budget_out(raw: str | None) -> BudgetOut:
    try:
        value = json.loads(raw or "{}")
    except ValueError:
        value = {}
    if not isinstance(value, dict):
        value = {}

    budget = BudgetOut(
        transport=float(value.get("transport", 0)),
        accommodation=float(value.get("accommodation", 0)),
        food=float(value.get("food", 0)),
        activities=float(value.get("activities", 0)),
    )
    budget.total = (
        budget.transport
        + budget.accommodation
        + budget.food
        + budget.activities
    )
    return budget


def _group_details(ids: list[str]) -> dict[str, dict[str, list[Row]]]:
    """Fetch attractions, restaurants, stays and transport for the ids."""
    grouped: dict[str, dict[str, list[Row]]] = {
        key: {destination_id: [] for destination_id in ids}
        for key in DETAIL_QUERIES
    }
    if not ids:
        return grouped

    with session() as db:
        for key, query in DETAIL_QUERIES.items():
            for row in db.execute(query, (ids,)).fetchall():
                grouped[key][row["destination_id"]].append(row)

    return grouped


def _row_to_destination(
    row: Row, details: dict[str, dict[str, list[Row]]]
) -> DestinationOut:
    did = row["id"]

    base_rating = float(row["rating"])
    base_reviews = int(row["reviews"])
    user_count = int(row.get("user_review_count") or 0)
    user_rating = float(row.get("user_avg_rating") or 0)

    rating = base_rating
    reviews = base_reviews + user_count
    if user_count:
        rating = round(
            (base_rating * base_reviews + user_rating * user_count) / reviews, 2
        )

    return DestinationOut(
        id=did,
        name=row["name"],
        country=row["country"],
        region=row["region"],
        category=row["category"],
        summary=row["summary"],
        description=row["description"],
        highlights=json.loads(row["highlights"]),
        tags=json.loads(row["tags"]),
        rating=rating,
        reviews=reviews,
        best_season=row["best_season"],
        price_level=row["price_level"],
        gradient_index=row["gradient_index"],
        icon=row["icon"],
        latitude=row.get("latitude") or 0,
        longitude=row.get("longitude") or 0,
        photo=row.get("photo") or "",
        attractions=[
            AttractionOut(
                name=item["name"],
                category=item["category"],
                distance_km=item["distance_km"],
                latitude=item["latitude"],
                longitude=item["longitude"],
                summary=item["summary"],
            )
            for item in details["attractions"].get(did, [])
        ],
        restaurants=[
            RestaurantOut(
                name=item["name"],
                cuisine=item["cuisine"],
                signature_dish=item["signature_dish"],
                avg_cost=item["avg_cost"],
                rating=item["rating"],
                summary=item["summary"],
            )
            for item in details["restaurants"].get(did, [])
        ],
        accommodations=[
            AccommodationOut(
                name=item["name"],
                type=item["type"],
                price_per_night=item["price_per_night"],
                rating=item["rating"],
                summary=item["summary"],
            )
            for item in details["accommodations"].get(did, [])
        ],
        transport=[
            TransportOptionOut(
                mode=item["mode"],
                origin=item["origin"],
                duration_hours=item["duration_hours"],
                cost=item["cost"],
                best_for=item["best_for"],
                note=item["note"],
            )
            for item in details["transport_options"].get(did, [])
        ],
        budget=_budget_out(row.get("budget")),
    )


def _build(rows: list[Row]) -> list[DestinationOut]:
    details = _group_details([row["id"] for row in rows])
    return [_row_to_destination(row, details) for row in rows]


def _review_rows(db: Connection, destination_id: str) -> list[ReviewOut]:
    rows = db.execute(
        """
        SELECT r.id, r.rating, r.body, r.created_at, u.name AS user_name
        FROM reviews r
        JOIN users u ON u.id = r.user_id
        WHERE r.destination_id = %s
        ORDER BY r.created_at DESC
        """,
        (destination_id,),
    ).fetchall()
    return [
        ReviewOut(
            id=row["id"],
            user_name=row["user_name"],
            rating=row["rating"],
            body=row["body"],
            created_at=datetime.fromisoformat(row["created_at"]),
        )
        for row in rows
    ]


def _ensure_destination(destination_id: str) -> None:
    with session() as db:
        found = db.execute(
            "SELECT id FROM destinations WHERE id = %s", (destination_id,)
        ).fetchone()
    if found is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="We couldn't find that destination.",
        )


@router.get("/divisions", response_model=list[DivisionOut])
def list_divisions() -> list[DivisionOut]:
    with session() as db:
        rows = db.execute(
            """
            SELECT region, COUNT(*) AS destination_count
            FROM destinations GROUP BY region
            """
        ).fetchall()

    counts = {row["region"]: int(row["destination_count"]) for row in rows}
    return [
        DivisionOut(name=division, destination_count=counts[division])
        for division in DIVISIONS
        if division in counts
    ]


@router.get("", response_model=list[DestinationOut])
def list_destinations(
    q: str = Query(default="", max_length=120),
    category: str = Query(default="All", max_length=40),
    division: str = Query(default="All", max_length=40),
) -> list[DestinationOut]:
    query = """
        SELECT d.*,
            (SELECT COUNT(*) FROM reviews r WHERE r.destination_id = d.id)
                AS user_review_count,
            (SELECT COALESCE(AVG(r.rating), 0) FROM reviews r
                WHERE r.destination_id = d.id) AS user_avg_rating
        FROM destinations d
        WHERE (%s = 'All' OR d.category = %s)
          AND (%s = 'All' OR d.region = %s)
    """
    params: list[str] = [category, category, division, division]

    normalized = q.strip().lower()
    if normalized:
        query += """
            AND lower(
                d.name || ' ' || d.country || ' ' || d.region || ' ' ||
                d.category || ' ' || d.summary || ' ' || d.tags
            ) LIKE %s
        """
        params.append(f"%{normalized}%")

    query += " ORDER BY d.rating DESC, d.name ASC"

    with session() as db:
        rows = db.execute(query, params).fetchall()

    return _build(rows)


@router.get("/{destination_id}", response_model=DestinationOut)
def get_destination(destination_id: str) -> DestinationOut:
    with session() as db:
        row = db.execute(
            """
            SELECT d.*,
                (SELECT COUNT(*) FROM reviews r WHERE r.destination_id = d.id)
                    AS user_review_count,
                (SELECT COALESCE(AVG(r.rating), 0) FROM reviews r
                    WHERE r.destination_id = d.id) AS user_avg_rating
            FROM destinations d WHERE d.id = %s
            """,
            (destination_id,),
        ).fetchone()

    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="We couldn't find that destination.",
        )
    return _build([row])[0]


@router.get("/{destination_id}/reviews", response_model=list[ReviewOut])
def list_reviews(destination_id: str) -> list[ReviewOut]:
    _ensure_destination(destination_id)
    with session() as db:
        return _review_rows(db, destination_id)


@router.post(
    "/{destination_id}/reviews",
    response_model=list[ReviewOut],
    status_code=status.HTTP_201_CREATED,
)
def add_review(
    destination_id: str,
    payload: ReviewIn,
    user: Row = Depends(get_current_user),
) -> list[ReviewOut]:
    _ensure_destination(destination_id)

    with session() as db:
        db.execute(
            """
            INSERT INTO reviews (
                id, destination_id, user_id, rating, body, created_at
            ) VALUES (%s, %s, %s, %s, %s, %s)
            ON CONFLICT (destination_id, user_id) DO UPDATE SET
                rating = excluded.rating,
                body = excluded.body,
                created_at = excluded.created_at
            """,
            (
                f"{destination_id}:{user['id']}",
                destination_id,
                user["id"],
                payload.rating,
                payload.body,
                datetime.now().isoformat(),
            ),
        )
        return _review_rows(db, destination_id)
