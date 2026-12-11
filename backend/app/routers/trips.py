from __future__ import annotations

import json
import uuid
from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException, Response, status

from ..db import TRIP_STATUSES, Connection, Row, session
from ..deps import get_current_user
from ..schemas import (
    ActivityIn,
    ActivityOut,
    ChecklistItemOut,
    JournalEntryOut,
    TripIn,
    TripOut,
    TripUpdate,
)

router = APIRouter()


def _new_id(prefix: str) -> str:
    return f"{prefix}_{uuid.uuid4().hex[:16]}"


def _iso(value: datetime) -> str:
    return value.isoformat()


def _as_datetime(value: datetime | str) -> datetime:
    return value if isinstance(value, datetime) else datetime.fromisoformat(value)


def _validate_dates(start: datetime | str, end: datetime | str) -> None:
    if _as_datetime(end).date() < _as_datetime(start).date():
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="The end date can't be before the start date.",
        )


def _activity_out(row: Row) -> ActivityOut:
    return ActivityOut(
        id=row["id"],
        title=row["title"],
        date=row["date"],
        location=row["location"],
        category=row["category"],
        time=row["time"],
        notes=row["notes"],
    )


def _checklist_out(raw: str | None) -> list[ChecklistItemOut]:
    try:
        items = json.loads(raw or "[]")
    except ValueError:
        return []
    if not isinstance(items, list):
        return []
    return [
        ChecklistItemOut(
            id=str(item.get("id", "")),
            title=str(item.get("title", "")),
            done=bool(item.get("done", False)),
        )
        for item in items
        if isinstance(item, dict) and item.get("title")
    ]


def _checklist_json(items: list) -> str:
    return json.dumps(
        [
            {
                "id": item.id or _new_id("check"),
                "title": item.title,
                "done": item.done,
            }
            for item in items
        ]
    )


def _journal_out(raw: str | None) -> list[JournalEntryOut]:
    try:
        entries = json.loads(raw or "[]")
    except ValueError:
        return []
    if not isinstance(entries, list):
        return []
    result: list[JournalEntryOut] = []
    for entry in entries:
        if not isinstance(entry, dict) or not entry.get("title"):
            continue
        try:
            date = _as_datetime(entry.get("date") or datetime.now())
        except (TypeError, ValueError):
            date = datetime.now()
        result.append(
            JournalEntryOut(
                id=str(entry.get("id", "")),
                date=date,
                title=str(entry["title"]),
                body=str(entry.get("body", "")),
            )
        )
    result.sort(key=lambda item: item.date)
    return result


def _journal_json(entries: list) -> str:
    return json.dumps(
        [
            {
                "id": entry.id or _new_id("journal"),
                "date": _iso(entry.date),
                "title": entry.title,
                "body": entry.body,
            }
            for entry in entries
        ]
    )


def _trip_out(db: Connection, row: Row) -> TripOut:
    activities = db.execute(
        """
        SELECT * FROM activities
        WHERE trip_id = %s
        ORDER BY date ASC, COALESCE(time, '00:00') ASC, position ASC
        """,
        (row["id"],),
    ).fetchall()

    return TripOut(
        id=row["id"],
        title=row["title"],
        destination_id=row["destination_id"],
        destination_name=row["destination_name"],
        destination_country=row["destination_country"],
        start_date=row["start_date"],
        end_date=row["end_date"],
        created_at=row["created_at"],
        notes=row["notes"],
        gradient_index=row["gradient_index"],
        status=row.get("status") or "planned",
        checklist=_checklist_out(row.get("checklist")),
        journal=_journal_out(row.get("journal")),
        activities=[_activity_out(activity) for activity in activities],
    )


def _get_trip_row(
    db: Connection, trip_id: str, user_id: str
) -> Row:
    row = db.execute(
        "SELECT * FROM trips WHERE id = %s AND user_id = %s", (trip_id, user_id)
    ).fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="We couldn't find that trip. It may have been deleted.",
        )
    return row


@router.get("", response_model=list[TripOut])
def list_trips(user: Row = Depends(get_current_user)) -> list[TripOut]:
    with session() as db:
        rows = db.execute(
            "SELECT * FROM trips WHERE user_id = %s ORDER BY start_date ASC",
            (user["id"],),
        ).fetchall()
        return [_trip_out(db, row) for row in rows]


@router.post("", response_model=TripOut, status_code=status.HTTP_201_CREATED)
def create_trip(
    payload: TripIn, user: Row = Depends(get_current_user)
) -> TripOut:
    _validate_dates(payload.start_date, payload.end_date)
    trip_id = payload.id or _new_id("trip")

    with session() as db:
        exists = db.execute(
            "SELECT id FROM trips WHERE id = %s", (trip_id,)
        ).fetchone()
        if exists is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="That trip already exists.",
            )

        db.execute(
            """
            INSERT INTO trips (
                id, user_id, title, destination_id, destination_name,
                destination_country, start_date, end_date, created_at, notes,
                gradient_index, status, checklist, journal
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """,
            (
                trip_id,
                user["id"],
                payload.title,
                payload.destination_id,
                payload.destination_name,
                payload.destination_country,
                _iso(payload.start_date),
                _iso(payload.end_date),
                datetime.now().isoformat(),
                payload.notes,
                payload.gradient_index,
                "planned",
                "[]",
                "[]",
            ),
        )
        row = _get_trip_row(db, trip_id, user["id"])
        return _trip_out(db, row)


@router.get("/{trip_id}", response_model=TripOut)
def get_trip(
    trip_id: str, user: Row = Depends(get_current_user)
) -> TripOut:
    with session() as db:
        return _trip_out(db, _get_trip_row(db, trip_id, user["id"]))


@router.patch("/{trip_id}", response_model=TripOut)
def update_trip(
    trip_id: str,
    payload: TripUpdate,
    user: Row = Depends(get_current_user),
) -> TripOut:
    changes = payload.model_dump(exclude_unset=True, by_alias=False)

    with session() as db:
        row = _get_trip_row(db, trip_id, user["id"])

        start = changes.get("start_date", row["start_date"])
        end = changes.get("end_date", row["end_date"])
        _validate_dates(start, end)

        if "status" in changes and changes["status"] not in TRIP_STATUSES:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="That trip status isn't one we recognise.",
            )

        checklist = changes.pop("checklist", None)
        if checklist is not None:
            changes["checklist"] = _checklist_json(payload.checklist or [])

        journal = changes.pop("journal", None)
        if journal is not None:
            changes["journal"] = _journal_json(payload.journal or [])

        columns = {
            "title": "title",
            "destination_id": "destination_id",
            "destination_name": "destination_name",
            "destination_country": "destination_country",
            "start_date": "start_date",
            "end_date": "end_date",
            "notes": "notes",
            "gradient_index": "gradient_index",
            "status": "status",
            "checklist": "checklist",
            "journal": "journal",
        }

        assignments = []
        values: list[object] = []
        for field, column in columns.items():
            if field not in changes:
                continue
            value = changes[field]
            if isinstance(value, datetime):
                value = _iso(value)
            assignments.append(f"{column} = %s")
            values.append(value)

        if assignments:
            values.extend([trip_id, user["id"]])
            db.execute(
                f"UPDATE trips SET {', '.join(assignments)} "
                "WHERE id = %s AND user_id = %s",
                values,
            )

        return _trip_out(db, _get_trip_row(db, trip_id, user["id"]))


@router.delete("/{trip_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_trip(
    trip_id: str, user: Row = Depends(get_current_user)
) -> Response:
    with session() as db:
        _get_trip_row(db, trip_id, user["id"])
        db.execute(
            "DELETE FROM trips WHERE id = %s AND user_id = %s",
            (trip_id, user["id"]),
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)


_ACTIVITY_CATEGORY = {
    "Beach": "Adventure",
    "Mountain": "Adventure",
    "Adventure": "Adventure",
    "Culture": "Culture",
    "City": "Culture",
    "Nature": "Sightseeing",
}


@router.post("/{trip_id}/itinerary", response_model=TripOut)
def generate_itinerary(
    trip_id: str, user: Row = Depends(get_current_user)
) -> TripOut:
    """Fill a fresh trip with one activity per day from its destination."""
    with session() as db:
        row = _get_trip_row(db, trip_id, user["id"])

        existing = db.execute(
            "SELECT COUNT(*) AS count FROM activities WHERE trip_id = %s",
            (trip_id,),
        ).fetchone()["count"]
        if existing:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="This trip already has an itinerary. Edit its "
                "activities instead.",
            )

        destination = db.execute(
            "SELECT * FROM destinations WHERE id = %s",
            (row["destination_id"],),
        ).fetchone()
        if destination is None:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="We don't have itinerary ideas for this destination "
                "yet. Add activities yourself instead.",
            )

        try:
            highlights = json.loads(destination["highlights"])
        except ValueError:
            highlights = []
        if not highlights:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="We don't have itinerary ideas for this destination "
                "yet. Add activities yourself instead.",
            )

        start = _as_datetime(row["start_date"])
        end = _as_datetime(row["end_date"])
        days = (end.date() - start.date()).days + 1
        category = _ACTIVITY_CATEGORY.get(destination["category"], "Sightseeing")
        location = destination["name"]

        for index in range(days):
            title = highlights[index % len(highlights)]
            db.execute(
                """
                INSERT INTO activities (
                    id, trip_id, title, date, location, category, time, notes,
                    position
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                """,
                (
                    _new_id("activity"),
                    trip_id,
                    title,
                    _iso(start + timedelta(days=index)),
                    location,
                    category,
                    "09:00",
                    "",
                    index,
                ),
            )

        return _trip_out(db, _get_trip_row(db, trip_id, user["id"]))


@router.post(
    "/{trip_id}/activities",
    response_model=ActivityOut,
    status_code=status.HTTP_201_CREATED,
)
def create_activity(
    trip_id: str,
    payload: ActivityIn,
    user: Row = Depends(get_current_user),
) -> ActivityOut:
    activity_id = payload.id or _new_id("activity")

    with session() as db:
        _get_trip_row(db, trip_id, user["id"])

        exists = db.execute(
            "SELECT id FROM activities WHERE id = %s", (activity_id,)
        ).fetchone()
        if exists is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="That activity already exists.",
            )

        position = db.execute(
            "SELECT COUNT(*) AS count FROM activities WHERE trip_id = %s",
            (trip_id,),
        ).fetchone()["count"]

        db.execute(
            """
            INSERT INTO activities (
                id, trip_id, title, date, location, category, time, notes,
                position
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """,
            (
                activity_id,
                trip_id,
                payload.title,
                _iso(payload.date),
                payload.location,
                payload.category,
                payload.time,
                payload.notes,
                position,
            ),
        )

        row = db.execute(
            "SELECT * FROM activities WHERE id = %s", (activity_id,)
        ).fetchone()
    return _activity_out(row)


@router.patch(
    "/{trip_id}/activities/{activity_id}", response_model=ActivityOut
)
def update_activity(
    trip_id: str,
    activity_id: str,
    payload: ActivityIn,
    user: Row = Depends(get_current_user),
) -> ActivityOut:
    with session() as db:
        _get_trip_row(db, trip_id, user["id"])
        existing = db.execute(
            "SELECT id FROM activities WHERE id = %s AND trip_id = %s",
            (activity_id, trip_id),
        ).fetchone()
        if existing is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="That activity is no longer here.",
            )

        db.execute(
            """
            UPDATE activities SET
                title = %s, date = %s, location = %s, category = %s, time = %s,
                notes = %s
            WHERE id = %s AND trip_id = %s
            """,
            (
                payload.title,
                _iso(payload.date),
                payload.location,
                payload.category,
                payload.time,
                payload.notes,
                activity_id,
                trip_id,
            ),
        )
        row = db.execute(
            "SELECT * FROM activities WHERE id = %s", (activity_id,)
        ).fetchone()
    return _activity_out(row)


@router.delete(
    "/{trip_id}/activities/{activity_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_activity(
    trip_id: str,
    activity_id: str,
    user: Row = Depends(get_current_user),
) -> Response:
    with session() as db:
        _get_trip_row(db, trip_id, user["id"])
        db.execute(
            "DELETE FROM activities WHERE id = %s AND trip_id = %s",
            (activity_id, trip_id),
        )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
