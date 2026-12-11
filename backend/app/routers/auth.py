from __future__ import annotations

import uuid
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status

from ..db import Row, session
from ..deps import get_current_user
from ..schemas import (
    AuthResponse,
    ChangePasswordRequest,
    LoginRequest,
    MessageOut,
    RegisterRequest,
    UpdateProfileRequest,
    UserOut,
)
from ..security import create_access_token, hash_password, verify_password

router = APIRouter()


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


@router.post(
    "/register", response_model=AuthResponse, status_code=status.HTTP_201_CREATED
)
def register(payload: RegisterRequest) -> AuthResponse:
    user_id = f"user_{uuid.uuid4().hex[:16]}"

    with session() as db:
        existing = db.execute(
            "SELECT id FROM users WHERE email = %s", (payload.email,)
        ).fetchone()
        if existing is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail=(
                    "An account with this email already exists. "
                    "Try signing in."
                ),
            )

        db.execute(
            """
            INSERT INTO users (id, name, email, bio, password_hash, created_at)
            VALUES (%s, %s, %s, '', %s, %s)
            """,
            (
                user_id,
                payload.name,
                payload.email,
                hash_password(payload.password),
                _now(),
            ),
        )
        user = db.execute(
            "SELECT * FROM users WHERE id = %s", (user_id,)
        ).fetchone()

    return AuthResponse(
        token=create_access_token(user_id), user=UserOut(**dict(user))
    )


@router.post("/login", response_model=AuthResponse)
def login(payload: LoginRequest) -> AuthResponse:
    with session() as db:
        user = db.execute(
            "SELECT * FROM users WHERE email = %s", (payload.email,)
        ).fetchone()

    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=(
                "We couldn't find an account for that email. "
                "Try creating one instead."
            ),
        )

    if not verify_password(payload.password, user["password_hash"]):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="That password doesn't match. Please try again.",
        )

    return AuthResponse(
        token=create_access_token(user["id"]), user=UserOut(**dict(user))
    )


@router.get("/me", response_model=UserOut)
def me(user: Row = Depends(get_current_user)) -> UserOut:
    return UserOut(**dict(user))


@router.patch("/me", response_model=UserOut)
def update_me(
    payload: UpdateProfileRequest,
    user: Row = Depends(get_current_user),
) -> UserOut:
    with session() as db:
        db.execute(
            "UPDATE users SET name = %s, bio = %s WHERE id = %s",
            (payload.name, payload.bio, user["id"]),
        )
        updated = db.execute(
            "SELECT * FROM users WHERE id = %s", (user["id"],)
        ).fetchone()
    return UserOut(**dict(updated))


@router.post("/change-password", response_model=MessageOut)
def change_password(
    payload: ChangePasswordRequest,
    user: Row = Depends(get_current_user),
) -> MessageOut:
    if not verify_password(payload.current_password, user["password_hash"]):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Your current password is incorrect.",
        )

    with session() as db:
        db.execute(
            "UPDATE users SET password_hash = %s WHERE id = %s",
            (hash_password(payload.new_password), user["id"]),
        )

    return MessageOut(message="Password updated.")
