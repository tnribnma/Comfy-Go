from __future__ import annotations

import os
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

load_dotenv(BASE_DIR / ".env")

DATABASE_URL = os.getenv(
    "COMFYGO_DATABASE_URL",
    "postgresql://comfygo:comfygo@localhost:5432/comfygo",
)
DB_POOL_SIZE = int(os.getenv("COMFYGO_DB_POOL_SIZE", "10"))

JWT_SECRET = os.getenv(
    "COMFYGO_JWT_SECRET",
    "dev-only-change-me-comfygo-secret",
)
JWT_ALGORITHM = "HS256"
TOKEN_TTL_DAYS = int(os.getenv("COMFYGO_TOKEN_TTL_DAYS", "30"))

CORS_ORIGINS = [
    origin.strip()
    for origin in os.getenv("COMFYGO_CORS_ORIGINS", "*").split(",")
    if origin.strip()
]

DESTINATION_SEED_PATH = DATA_DIR / "destinations.json"
