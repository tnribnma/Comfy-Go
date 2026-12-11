from __future__ import annotations
import re
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, field_validator
from pydantic.alias_generators import to_camel

EMAIL_PATTERN = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
TIME_PATTERN = re.compile(r"^([01]\d|2[0-3]):[0-5]\d$")


class ApiModel(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel,
        populate_by_name=True,
        from_attributes=True,
    )


class UserOut(ApiModel):
    id: str
    name: str
    email: str
    bio: str
    created_at: datetime


class RegisterRequest(ApiModel):
    name: str = Field(min_length=1, max_length=80)
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=8, max_length=128)

    @field_validator("name")
    @classmethod
    def _clean_name(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Please tell us your name.")
        return cleaned

    @field_validator("email")
    @classmethod
    def _clean_email(cls, value: str) -> str:
        cleaned = value.strip().lower()
        if not EMAIL_PATTERN.match(cleaned):
            raise ValueError("That email doesn't look right.")
        return cleaned


class LoginRequest(ApiModel):
    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def _clean_email(cls, value: str) -> str:
        return value.strip().lower()


class AuthResponse(ApiModel):
    token: str
    user: UserOut


class UpdateProfileRequest(ApiModel):
    name: str = Field(min_length=1, max_length=80)
    bio: str = Field(default="", max_length=200)

    @field_validator("name")
    @classmethod
    def _clean_name(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Please tell us your name.")
        return cleaned

    @field_validator("bio")
    @classmethod
    def _clean_bio(cls, value: str) -> str:
        return value.strip()


class ChangePasswordRequest(ApiModel):
    current_password: str = Field(min_length=1, max_length=128)
    new_password: str = Field(min_length=8, max_length=128)


class AttractionOut(ApiModel):
    name: str
    category: str
    distance_km: float
    latitude: float
    longitude: float
    summary: str = ""


class RestaurantOut(ApiModel):
    name: str
    cuisine: str
    signature_dish: str
    avg_cost: float
    rating: float
    summary: str = ""


class AccommodationOut(ApiModel):
    name: str
    type: str
    price_per_night: float
    rating: float
    summary: str = ""


class TransportOptionOut(ApiModel):
    mode: str
    origin: str
    duration_hours: float
    cost: float
    best_for: str
    note: str = ""


class BudgetOut(ApiModel):
    transport: float = 0
    accommodation: float = 0
    food: float = 0
    activities: float = 0
    total: float = 0


class DestinationOut(ApiModel):
    id: str
    name: str
    country: str
    region: str
    category: str
    summary: str
    description: str
    highlights: list[str]
    tags: list[str]
    rating: float
    reviews: int
    best_season: str
    price_level: int
    gradient_index: int
    icon: str
    latitude: float
    longitude: float
    photo: str = ""
    attractions: list[AttractionOut] = []
    restaurants: list[RestaurantOut] = []
    accommodations: list[AccommodationOut] = []
    transport: list[TransportOptionOut] = []
    budget: BudgetOut = BudgetOut()


class ReviewIn(ApiModel):
    rating: int = Field(ge=1, le=5)
    body: str = Field(default="", max_length=1000)

    @field_validator("body")
    @classmethod
    def _clean_body(cls, value: str) -> str:
        return value.strip()


class ReviewOut(ApiModel):
    id: str
    user_name: str
    rating: int
    body: str
    created_at: datetime


class DivisionOut(ApiModel):
    name: str
    destination_count: int

class ActivityIn(ApiModel):
    id: str | None = Field(default=None, max_length=64)
    title: str = Field(min_length=1, max_length=120)
    date: datetime
    location: str = Field(default="", max_length=160)
    category: str = Field(default="Sightseeing", max_length=40)
    time: str | None = None
    notes: str = Field(default="", max_length=1000)

    @field_validator("title")
    @classmethod
    def _clean_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Give this activity a name.")
        return cleaned

    @field_validator("time")
    @classmethod
    def _clean_time(cls, value: str | None) -> str | None:
        if value is None or value == "":
            return None
        if not TIME_PATTERN.match(value):
            raise ValueError("Time must look like 09:30.")
        return value


class ActivityOut(ApiModel):
    id: str
    title: str
    date: datetime
    location: str
    category: str
    time: str | None
    notes: str


class ChecklistItemIn(ApiModel):
    id: str | None = Field(default=None, max_length=64)
    title: str = Field(min_length=1, max_length=120)
    done: bool = False

    @field_validator("title")
    @classmethod
    def _clean_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Give this checklist item a name.")
        return cleaned


class ChecklistItemOut(ApiModel):
    id: str
    title: str
    done: bool


class JournalEntryIn(ApiModel):
    id: str | None = Field(default=None, max_length=64)
    date: datetime
    title: str = Field(min_length=1, max_length=120)
    body: str = Field(default="", max_length=4000)

    @field_validator("title")
    @classmethod
    def _clean_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Give this journal entry a title.")
        return cleaned

    @field_validator("body")
    @classmethod
    def _clean_body(cls, value: str) -> str:
        return value.strip()


class JournalEntryOut(ApiModel):
    id: str
    date: datetime
    title: str
    body: str


class TripIn(ApiModel):
    id: str | None = Field(default=None, max_length=64)
    title: str = Field(min_length=1, max_length=120)
    destination_id: str = Field(default="", max_length=64)
    destination_name: str = Field(default="", max_length=120)
    destination_country: str = Field(default="", max_length=120)
    start_date: datetime
    end_date: datetime
    notes: str = Field(default="", max_length=2000)
    gradient_index: int = 0

    @field_validator("title")
    @classmethod
    def _clean_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Give your trip a name.")
        return cleaned


class TripUpdate(ApiModel):
    title: str | None = Field(default=None, min_length=1, max_length=120)
    destination_id: str | None = Field(default=None, max_length=64)
    destination_name: str | None = Field(default=None, max_length=120)
    destination_country: str | None = Field(default=None, max_length=120)
    start_date: datetime | None = None
    end_date: datetime | None = None
    notes: str | None = Field(default=None, max_length=2000)
    gradient_index: int | None = None
    status: str | None = Field(default=None, max_length=20)
    checklist: list[ChecklistItemIn] | None = None
    journal: list[JournalEntryIn] | None = None


class TripOut(ApiModel):
    id: str
    title: str
    destination_id: str
    destination_name: str
    destination_country: str
    start_date: datetime
    end_date: datetime
    created_at: datetime
    notes: str
    gradient_index: int
    status: str
    checklist: list[ChecklistItemOut]
    journal: list[JournalEntryOut]
    activities: list[ActivityOut]


class ExpenseIn(ApiModel):
    id: str | None = Field(default=None, max_length=64)
    trip_id: str = Field(min_length=1, max_length=64)
    title: str = Field(min_length=1, max_length=120)
    amount: float = Field(ge=0, le=10_000_000)
    date: datetime
    category: str = Field(default="Other", max_length=40)
    notes: str = Field(default="", max_length=1000)

    @field_validator("title")
    @classmethod
    def _clean_title(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("Give this expense a name.")
        return cleaned


class ExpenseUpdate(ApiModel):
    title: str | None = Field(default=None, min_length=1, max_length=120)
    amount: float | None = Field(default=None, ge=0, le=10_000_000)
    date: datetime | None = None
    category: str | None = Field(default=None, max_length=40)
    notes: str | None = Field(default=None, max_length=1000)


class ExpenseOut(ApiModel):
    id: str
    trip_id: str
    title: str
    amount: float
    date: datetime
    category: str
    notes: str


class FavoritesOut(ApiModel):
    destination_ids: list[str]


class MessageOut(ApiModel):
    message: str
