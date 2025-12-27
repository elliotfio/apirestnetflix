from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from sqlalchemy import func, text

from ..database import get_db
from ..models import Genre, Show, ShowGenre, User
from ..schemas import (
    GenreCreate, GenreUpdate, GenreResponse,
    GenreStatistics, ShowBasicResponse, MessageResponse
)
from ..auth import get_current_user_required

router = APIRouter()


@router.get("/", response_model=List[GenreResponse])
async def get_genres(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    genres = db.query(Genre).order_by(Genre.name).offset(skip).limit(limit).all()
    return genres


@router.get("/statistics", response_model=List[GenreStatistics])
async def get_genre_statistics(db: Session = Depends(get_db)):
    result = db.execute(text("SELECT * FROM get_genre_statistics()"))
    rows = result.fetchall()
    
    statistics = []
    for row in rows:
        statistics.append(GenreStatistics(
            genre_name=row[0],
            total_shows=row[1] or 0,
            movies_count=row[2] or 0,
            tv_shows_count=row[3] or 0,
            avg_release_year=float(row[4]) if row[4] else None
        ))
    
    return statistics


@router.get("/{genre_id}", response_model=GenreResponse)
async def get_genre(genre_id: int, db: Session = Depends(get_db)):
    genre = db.query(Genre).filter(Genre.id == genre_id).first()
    
    if not genre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Genre avec l'ID {genre_id} non trouvé"
        )
    
    return genre


@router.get("/{genre_id}/shows", response_model=List[ShowBasicResponse])
async def get_shows_by_genre(
    genre_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    show_type: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    genre = db.query(Genre).filter(Genre.id == genre_id).first()
    
    if not genre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Genre avec l'ID {genre_id} non trouvé"
        )
    
    query = db.query(Show).join(ShowGenre).filter(ShowGenre.genre_id == genre_id)
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    shows = query.order_by(Show.title).offset(skip).limit(limit).all()
    
    return shows


@router.get("/name/{genre_name}/shows", response_model=List[ShowBasicResponse])
async def get_shows_by_genre_name(
    genre_name: str,
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    result = db.execute(
        text("SELECT * FROM get_shows_by_genre(:genre_name)"),
        {"genre_name": genre_name}
    )
    rows = result.fetchall()
    
    shows = []
    for row in rows[:limit]:
        shows.append(ShowBasicResponse(
            id=row[0],
            title=row[1],
            show_type=row[2],
            director=row[3],
            release_year=row[4],
            rating=row[5],
            duration=None
        ))
    
    return shows


@router.post("/", response_model=GenreResponse, status_code=status.HTTP_201_CREATED)
async def create_genre(
    genre_data: GenreCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    existing = db.query(Genre).filter(
        func.lower(Genre.name) == genre_data.name.lower()
    ).first()
    
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Un genre avec le nom '{genre_data.name}' existe déjà"
        )
    
    new_genre = Genre(
        name=genre_data.name,
        description=genre_data.description
    )
    
    db.add(new_genre)
    db.commit()
    db.refresh(new_genre)
    
    return new_genre


@router.put("/{genre_id}", response_model=GenreResponse)
async def update_genre(
    genre_id: int,
    genre_data: GenreUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    genre = db.query(Genre).filter(Genre.id == genre_id).first()
    
    if not genre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Genre avec l'ID {genre_id} non trouvé"
        )
    
    if genre_data.name and genre_data.name.lower() != genre.name.lower():
        existing = db.query(Genre).filter(
            func.lower(Genre.name) == genre_data.name.lower()
        ).first()
        
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Un genre avec le nom '{genre_data.name}' existe déjà"
            )
        
        genre.name = genre_data.name
    
    if genre_data.description is not None:
        genre.description = genre_data.description
    
    db.commit()
    db.refresh(genre)
    
    return genre


@router.patch("/{genre_id}", response_model=GenreResponse)
async def patch_genre(
    genre_id: int,
    genre_data: GenreUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    return await update_genre(genre_id, genre_data, db, current_user)


@router.delete("/{genre_id}", response_model=MessageResponse)
async def delete_genre(
    genre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    genre = db.query(Genre).filter(Genre.id == genre_id).first()
    
    if not genre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Genre avec l'ID {genre_id} non trouvé"
        )
    
    name = genre.name
    db.delete(genre)
    db.commit()
    
    return MessageResponse(
        message=f"Genre '{name}' supprimé avec succès",
        success=True
    )
