from datetime import date, datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, Field, ConfigDict


class UserBase(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    email: EmailStr


class UserCreate(UserBase):
    password: str = Field(..., min_length=6)


class UserUpdate(BaseModel):
    username: Optional[str] = Field(None, min_length=3, max_length=50)
    email: Optional[EmailStr] = None
    password: Optional[str] = Field(None, min_length=6)
    is_active: Optional[bool] = None


class UserResponse(UserBase):
    id: int
    is_active: bool
    is_admin: bool
    created_at: datetime
    
    model_config = ConfigDict(from_attributes=True)


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    username: Optional[str] = None
    user_id: Optional[int] = None


class LoginRequest(BaseModel):
    username: str
    password: str


class GenreBase(BaseModel):
    name: str = Field(..., min_length=2, max_length=100)
    description: Optional[str] = None


class GenreCreate(GenreBase):
    pass


class GenreUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=2, max_length=100)
    description: Optional[str] = None


class GenreResponse(GenreBase):
    id: int
    created_at: datetime
    
    model_config = ConfigDict(from_attributes=True)


class GenreWithShows(GenreResponse):
    shows: List["ShowBasicResponse"] = []


class GenreStatistics(BaseModel):
    genre_name: str
    total_shows: int
    movies_count: int
    tv_shows_count: int
    avg_release_year: Optional[float] = None


class ShowBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=255)
    show_type: str = Field(..., pattern="^(Movie|TV Show)$")
    director: Optional[str] = Field(None, max_length=255)
    cast_members: Optional[str] = None
    country: Optional[str] = Field(None, max_length=100)
    date_added: Optional[date] = None
    release_year: Optional[int] = Field(None, ge=1888, le=2030)
    rating: Optional[str] = Field(None, max_length=20)
    duration: Optional[str] = Field(None, max_length=50)
    description: Optional[str] = None


class ShowCreate(ShowBase):
    genre_ids: Optional[List[int]] = None


class ShowUpdate(BaseModel):
    title: Optional[str] = Field(None, min_length=1, max_length=255)
    show_type: Optional[str] = Field(None, pattern="^(Movie|TV Show)$")
    director: Optional[str] = Field(None, max_length=255)
    cast_members: Optional[str] = None
    country: Optional[str] = Field(None, max_length=100)
    date_added: Optional[date] = None
    release_year: Optional[int] = Field(None, ge=1888, le=2030)
    rating: Optional[str] = Field(None, max_length=20)
    duration: Optional[str] = Field(None, max_length=50)
    description: Optional[str] = None
    genre_ids: Optional[List[int]] = None


class ShowBasicResponse(BaseModel):
    id: int
    title: str
    show_type: str
    director: Optional[str] = None
    release_year: Optional[int] = None
    rating: Optional[str] = None
    duration: Optional[str] = None
    
    model_config = ConfigDict(from_attributes=True)


class ShowResponse(ShowBase):
    id: int
    created_at: datetime
    updated_at: datetime
    genres: List[GenreResponse] = []
    
    model_config = ConfigDict(from_attributes=True)


class ShowSearchResult(BaseModel):
    id: int
    title: str
    show_type: str
    director: Optional[str] = None
    release_year: Optional[int] = None
    rating: Optional[str] = None
    description: Optional[str] = None
    relevance: float


class AuditLogResponse(BaseModel):
    id: int
    table_name: str
    operation: str
    record_id: Optional[int] = None
    old_data: Optional[dict] = None
    new_data: Optional[dict] = None
    changed_by: Optional[str] = None
    changed_at: datetime
    
    model_config = ConfigDict(from_attributes=True)


class MessageResponse(BaseModel):
    message: str
    success: bool = True


class PaginatedResponse(BaseModel):
    items: List
    total: int
    page: int
    page_size: int
    total_pages: int


class ErrorResponse(BaseModel):
    detail: str
    error_code: Optional[str] = None


GenreWithShows.model_rebuild()
