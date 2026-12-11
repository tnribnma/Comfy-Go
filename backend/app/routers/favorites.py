from __future__ import annotations

from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, status

from ..db import Connection, Row, session
from ..deps import get_current_user
from ..schemas import FavoritesOut

router = APIRouter()


def _list(db: Connection, user_id: str) -> list[str]:
    rows = db.execute(
        """
        SELECT destination_id FROM favorites
        WHERE user_id = %s
        ORDER BY created_at DESC
        """,
        (user_id,),
    ).fetchall()
    return [row["destination_id"] for row in rows]


@router.get("", response_model=FavoritesOut)
def list_favorites(
    user: Row = Depends(get_current_user),
) -> FavoritesOut:
    with session() as db:
        return FavoritesOut(destination_ids=_list(db, user["id"]))


@router.put("/{destination_id}", response_model=FavoritesOut)
def add_favorite(
    destination_id: str, user: Row = Depends(get_current_user)
) -> FavoritesOut:
    with session() as db:
        destination = db.execute(
            "SELECT id FROM destinations WHERE id = %s", (destination_id,)
        ).fetchone()
        if destination is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="We couldn't find that destination.",
            )

        db.execute(
            """
            INSERT INTO favorites (user_id, destination_id, created_at)
            VALUES (%s, %s, %s)
            ON CONFLICT(user_id, destination_id) DO NOTHING
            """,
            (user["id"], destination_id, datetime.now().isoformat()),
        )
        return FavoritesOut(destination_ids=_list(db, user["id"]))


@router.delete("/{destination_id}", response_model=FavoritesOut)
def remove_favorite(
    destination_id: str, user: Row = Depends(get_current_user)
) -> FavoritesOut:
    with session() as db:
        db.execute(
            "DELETE FROM favorites WHERE user_id = %s AND destination_id = %s",
            (user["id"], destination_id),
        )
        return FavoritesOut(destination_ids=_list(db, user["id"]))
