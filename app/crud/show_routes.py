from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import func

from ..database import get_db
from ..models import Show, Genre, ShowGenre, User
from ..schemas import ShowCreate, ShowUpdate, ShowResponse, MessageResponse
from ..auth import get_current_user_required

router = APIRouter()


@router.get("/", response_model=List[ShowResponse])
async def get_shows(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    show_type: Optional[str] = Query(None),
    country: Optional[str] = Query(None),
    year: Optional[int] = Query(None, ge=1888),
    rating: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(Show).options(joinedload(Show.genres))
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    if country:
        query = query.filter(Show.country.ilike(f"%{country}%"))
    if year:
        query = query.filter(Show.release_year == year)
    if rating:
        query = query.filter(Show.rating == rating)
    
    shows = query.order_by(Show.title).offset(skip).limit(limit).all()
    return shows


@router.get("/count")
async def count_shows(
    show_type: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(func.count(Show.id))
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    count = query.scalar()
    
    return {
        "total": count,
        "filter": {"show_type": show_type} if show_type else None
    }


@router.get("/movies", response_model=List[ShowResponse])
async def get_movies(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    movies = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.show_type == "Movie")\
        .order_by(Show.title)\
        .offset(skip).limit(limit).all()
    
    return movies


@router.get("/tv-shows", response_model=List[ShowResponse])
async def get_tv_shows(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    tv_shows = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.show_type == "TV Show")\
        .order_by(Show.title)\
        .offset(skip).limit(limit).all()
    
    return tv_shows


@router.get("/recent", response_model=List[ShowResponse])
async def get_recent_shows(
    limit: int = Query(10, ge=1, le=50),
    db: Session = Depends(get_db)
):
    shows = db.query(Show).options(joinedload(Show.genres))\
        .order_by(Show.date_added.desc().nullslast(), Show.created_at.desc())\
        .limit(limit).all()
    
    return shows


@router.get("/{show_id}", response_model=ShowResponse)
async def get_show(show_id: int, db: Session = Depends(get_db)):
    show = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.id == show_id).first()
    
    if not show:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Show avec l'ID {show_id} non trouvé"
        )
    
    return show


@router.post("/", response_model=ShowResponse, status_code=status.HTTP_201_CREATED)
async def create_show(
    show_data: ShowCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    new_show = Show(
        title=show_data.title,
        show_type=show_data.show_type,
        director=show_data.director,
        cast_members=show_data.cast_members,
        country=show_data.country,
        date_added=show_data.date_added,
        release_year=show_data.release_year,
        rating=show_data.rating,
        duration=show_data.duration,
        description=show_data.description
    )
    
    db.add(new_show)
    db.flush()
    
    if show_data.genre_ids:
        for genre_id in show_data.genre_ids:
            genre = db.query(Genre).filter(Genre.id == genre_id).first()
            if genre:
                show_genre = ShowGenre(show_id=new_show.id, genre_id=genre_id)
                db.add(show_genre)
    
    db.commit()
    db.refresh(new_show)
    
    show = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.id == new_show.id).first()
    
    return show


@router.put("/{show_id}", response_model=ShowResponse)
async def update_show(
    show_id: int,
    show_data: ShowUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    show = db.query(Show).filter(Show.id == show_id).first()
    
    if not show:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Show avec l'ID {show_id} non trouvé"
        )
    
    update_data = show_data.model_dump(exclude_unset=True, exclude={'genre_ids'})
    for field, value in update_data.items():
        setattr(show, field, value)
    
    if show_data.genre_ids is not None:
        db.query(ShowGenre).filter(ShowGenre.show_id == show_id).delete()
        
        for genre_id in show_data.genre_ids:
            genre = db.query(Genre).filter(Genre.id == genre_id).first()
            if genre:
                show_genre = ShowGenre(show_id=show_id, genre_id=genre_id)
                db.add(show_genre)
    
    db.commit()
    
    show = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.id == show_id).first()
    
    return show


@router.patch("/{show_id}", response_model=ShowResponse)
async def patch_show(
    show_id: int,
    show_data: ShowUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    return await update_show(show_id, show_data, db, current_user)


@router.delete("/{show_id}", response_model=MessageResponse)
async def delete_show(
    show_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    show = db.query(Show).filter(Show.id == show_id).first()
    
    if not show:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Show avec l'ID {show_id} non trouvé"
        )
    
    title = show.title
    db.delete(show)
    db.commit()
    
    return MessageResponse(
        message=f"Show '{title}' supprimé avec succès",
        success=True
    )


@router.post("/{show_id}/genres/{genre_id}", response_model=ShowResponse)
async def add_genre_to_show(
    show_id: int,
    genre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    show = db.query(Show).filter(Show.id == show_id).first()
    if not show:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Show avec l'ID {show_id} non trouvé"
        )
    
    genre = db.query(Genre).filter(Genre.id == genre_id).first()
    if not genre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Genre avec l'ID {genre_id} non trouvé"
        )
    
    existing = db.query(ShowGenre).filter(
        ShowGenre.show_id == show_id,
        ShowGenre.genre_id == genre_id
    ).first()
    
    if not existing:
        show_genre = ShowGenre(show_id=show_id, genre_id=genre_id)
        db.add(show_genre)
        db.commit()
    
    show = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.id == show_id).first()
    
    return show


@router.delete("/{show_id}/genres/{genre_id}", response_model=ShowResponse)
async def remove_genre_from_show(
    show_id: int,
    genre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user_required)
):
    show = db.query(Show).filter(Show.id == show_id).first()
    if not show:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Show avec l'ID {show_id} non trouvé"
        )
    
    db.query(ShowGenre).filter(
        ShowGenre.show_id == show_id,
        ShowGenre.genre_id == genre_id
    ).delete()
    
    db.commit()
    
    show = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.id == show_id).first()
    
    return show
