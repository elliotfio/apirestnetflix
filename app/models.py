from sqlalchemy import (
    Column, Integer, String, Text, Boolean, Date, 
    ForeignKey, TIMESTAMP, CheckConstraint
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from .database import Base


class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, nullable=False, index=True)
    email = Column(String(100), unique=True, nullable=False, index=True)
    hashed_password = Column(String(255), nullable=False)
    is_active = Column(Boolean, default=True)
    is_admin = Column(Boolean, default=False)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())
    updated_at = Column(TIMESTAMP, server_default=func.current_timestamp(), onupdate=func.current_timestamp())


class Genre(Base):
    __tablename__ = "genres"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), unique=True, nullable=False, index=True)
    description = Column(Text, nullable=True)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())
    
    shows = relationship("Show", secondary="show_genres", back_populates="genres")


class Show(Base):
    __tablename__ = "shows"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False, index=True)
    show_type = Column(String(20), nullable=False)
    director = Column(String(255), nullable=True)
    cast_members = Column(Text, nullable=True)
    country = Column(String(100), nullable=True)
    date_added = Column(Date, nullable=True)
    release_year = Column(Integer, nullable=True)
    rating = Column(String(20), nullable=True)
    duration = Column(String(50), nullable=True)
    description = Column(Text, nullable=True)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())
    updated_at = Column(TIMESTAMP, server_default=func.current_timestamp(), onupdate=func.current_timestamp())
    
    __table_args__ = (
        CheckConstraint("show_type IN ('Movie', 'TV Show')", name="chk_show_type"),
    )
    
    genres = relationship("Genre", secondary="show_genres", back_populates="shows")


class ShowGenre(Base):
    __tablename__ = "show_genres"
    
    id = Column(Integer, primary_key=True, index=True)
    show_id = Column(Integer, ForeignKey("shows.id", ondelete="CASCADE"), nullable=False)
    genre_id = Column(Integer, ForeignKey("genres.id", ondelete="CASCADE"), nullable=False)
    created_at = Column(TIMESTAMP, server_default=func.current_timestamp())


class AuditLog(Base):
    __tablename__ = "audit_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    table_name = Column(String(50), nullable=False, index=True)
    operation = Column(String(10), nullable=False, index=True)
    record_id = Column(Integer, nullable=True)
    old_data = Column(JSONB, nullable=True)
    new_data = Column(JSONB, nullable=True)
    changed_by = Column(String(100), nullable=True)
    changed_at = Column(TIMESTAMP, server_default=func.current_timestamp())
