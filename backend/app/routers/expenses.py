from __future__ import annotations

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, Response, status

from ..db import Connection, Row, session
from ..deps import get_current_user
from ..schemas import ExpenseIn, ExpenseOut, ExpenseUpdate

router = APIRouter()


def _expense_out(row: Row) -> ExpenseOut:
    return ExpenseOut(
        id=row["id"],
        trip_id=row["trip_id"],
        title=row["title"],
        amount=row["amount"],
        date=row["date"],
        category=row["category"],
        notes=row["notes"],
    )


def _require_trip(db: Connection, trip_id: str, user_id: str) -> None:
    row = db.execute(
        "SELECT id FROM trips WHERE id = %s AND user_id = %s", (trip_id, user_id)
    ).fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="We couldn't find the trip for that expense.",
        )


@router.get("", response_model=list[ExpenseOut])
def list_expenses(
    user: Row = Depends(get_current_user),
) -> list[ExpenseOut]:
    with session() as db:
        rows = db.execute(
            "SELECT * FROM expenses WHERE user_id = %s ORDER BY date DESC",
            (user["id"],),
        ).fetchall()
    return [_expense_out(row) for row in rows]


@router.post(
    "", response_model=ExpenseOut, status_code=status.HTTP_201_CREATED
)
def create_expense(
    payload: ExpenseIn, user: Row = Depends(get_current_user)
) -> ExpenseOut:
    expense_id = payload.id or f"expense_{uuid.uuid4().hex[:16]}"

    with session() as db:
        _require_trip(db, payload.trip_id, user["id"])
        exists = db.execute(
            "SELECT id FROM expenses WHERE id = %s", (expense_id,)
        ).fetchone()
        if exists is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="That expense already exists.",
            )

        db.execute(
            """
            INSERT INTO expenses (
                id, user_id, trip_id, title, amount, date, category, notes
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """,
            (
                expense_id,
                user["id"],
                payload.trip_id,
                payload.title,
                payload.amount,
                payload.date.isoformat(),
                payload.category,
                payload.notes,
            ),
        )

        row = db.execute(
            "SELECT * FROM expenses WHERE id = %s", (expense_id,)
        ).fetchone()
    return _expense_out(row)


@router.patch("/{expense_id}", response_model=ExpenseOut)
def update_expense(
    expense_id: str,
    payload: ExpenseUpdate,
    user: Row = Depends(get_current_user),
) -> ExpenseOut:
    changes = payload.model_dump(exclude_unset=True)

    with session() as db:
        existing = db.execute(
            "SELECT * FROM expenses WHERE id = %s AND user_id = %s",
            (expense_id, user["id"]),
        ).fetchone()
        if existing is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="That expense is no longer here.",
            )

        updated = {
            "title": changes.get("title", existing["title"]),
            "amount": changes.get("amount", existing["amount"]),
            "date": changes.get("date", existing["date"]),
            "category": changes.get("category", existing["category"]),
            "notes": changes.get("notes", existing["notes"]),
        }
        if isinstance(updated["date"], datetime):
            updated["date"] = updated["date"].isoformat()

        db.execute(
            """
            UPDATE expenses SET
                title = %s, amount = %s, date = %s, category = %s, notes = %s
            WHERE id = %s AND user_id = %s
            """,
            (
                updated["title"],
                updated["amount"],
                updated["date"],
                updated["category"],
                updated["notes"],
                expense_id,
                user["id"],
            ),
        )
        row = db.execute(
            "SELECT * FROM expenses WHERE id = %s", (expense_id,)
        ).fetchone()
    return _expense_out(row)


@router.delete("/{expense_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_expense(
    expense_id: str, user: Row = Depends(get_current_user)
) -> Response:
    with session() as db:
        result = db.execute(
            "DELETE FROM expenses WHERE id = %s AND user_id = %s",
            (expense_id, user["id"]),
        )
        if result.rowcount == 0:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="That expense is no longer here.",
            )
    return Response(status_code=status.HTTP_204_NO_CONTENT)
