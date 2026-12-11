from __future__ import annotations

from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .config import CORS_ORIGINS
from .db import close_pool, init_db
from .routers import auth, destinations, expenses, favorites, trips


@asynccontextmanager
async def lifespan(_: FastAPI):
    init_db()
    try:
        yield
    finally:
        close_pool()


def create_app() -> FastAPI:
    app = FastAPI(
        title="ComfyGo API",
        version="1.0.0",
        summary="Trips, itineraries, expenses and saved places for ComfyGo.",
        lifespan=lifespan,
    )

    app.add_middleware(
        CORSMiddleware,
        allow_origins=CORS_ORIGINS,
        allow_credentials=False,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    app.include_router(auth.router, prefix="/api/auth", tags=["auth"])
    app.include_router(
        destinations.router, prefix="/api/destinations", tags=["destinations"]
    )
    app.include_router(trips.router, prefix="/api/trips", tags=["trips"])
    app.include_router(expenses.router, prefix="/api/expenses", tags=["expenses"])
    app.include_router(
        favorites.router, prefix="/api/favorites", tags=["favorites"]
    )

    @app.get("/api/health", tags=["health"])
    def health() -> dict[str, str]:
        return {"status": "ok"}

    return app


app = create_app()
