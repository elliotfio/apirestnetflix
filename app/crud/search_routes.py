from typing import List, Optional

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import text

from ..database import get_db
from ..models import Show, Genre, ShowGenre
from ..schemas import ShowResponse, ShowSearchResult, GenreResponse

router = APIRouter()


@router.get("/", response_model=List[ShowSearchResult])
async def search_shows(
    q: str = Query(..., min_length=1),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    result = db.execute(
        text("SELECT * FROM search_shows(:query, :limit)"),
        {"query": q, "limit": limit}
    )
    rows = result.fetchall()
    
    results = []
    for row in rows:
        results.append(ShowSearchResult(
            id=row[0],
            title=row[1],
            show_type=row[2],
            director=row[3],
            release_year=row[4],
            rating=row[5],
            description=row[6],
            relevance=row[7]
        ))
    
    return results


@router.get("/shows", response_model=List[ShowResponse])
async def advanced_search(
    title: Optional[str] = Query(None),
    director: Optional[str] = Query(None),
    cast: Optional[str] = Query(None),
    country: Optional[str] = Query(None),
    show_type: Optional[str] = Query(None),
    year_from: Optional[int] = Query(None, ge=1888),
    year_to: Optional[int] = Query(None, le=2030),
    rating: Optional[str] = Query(None),
    genre: Optional[str] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    query = db.query(Show).options(joinedload(Show.genres))
    
    if title:
        query = query.filter(Show.title.ilike(f"%{title}%"))
    
    if director:
        query = query.filter(Show.director.ilike(f"%{director}%"))
    
    if cast:
        query = query.filter(Show.cast_members.ilike(f"%{cast}%"))
    
    if country:
        query = query.filter(Show.country.ilike(f"%{country}%"))
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    if rating:
        query = query.filter(Show.rating == rating)
    
    if year_from:
        query = query.filter(Show.release_year >= year_from)
    
    if year_to:
        query = query.filter(Show.release_year <= year_to)
    
    if genre:
        query = query.join(ShowGenre).join(Genre).filter(
            Genre.name.ilike(f"%{genre}%")
        )
    
    shows = query.order_by(Show.title).offset(skip).limit(limit).all()
    
    return shows


@router.get("/by-year/{year}", response_model=List[ShowResponse])
async def get_shows_by_year(
    year: int,
    show_type: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    query = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.release_year == year)
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    shows = query.order_by(Show.title).limit(limit).all()
    
    return shows


@router.get("/by-country/{country}", response_model=List[ShowResponse])
async def get_shows_by_country(
    country: str,
    show_type: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    query = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.country.ilike(f"%{country}%"))
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    shows = query.order_by(Show.title).limit(limit).all()
    
    return shows


@router.get("/by-rating/{rating}", response_model=List[ShowResponse])
async def get_shows_by_rating(
    rating: str,
    show_type: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    query = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.rating == rating)
    
    if show_type:
        query = query.filter(Show.show_type == show_type)
    
    shows = query.order_by(Show.title).limit(limit).all()
    
    return shows


@router.get("/by-director/{director}", response_model=List[ShowResponse])
async def get_shows_by_director(
    director: str,
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    shows = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.director.ilike(f"%{director}%"))\
        .order_by(Show.title).limit(limit).all()
    
    return shows


@router.get("/by-actor/{actor}", response_model=List[ShowResponse])
async def get_shows_by_actor(
    actor: str,
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    shows = db.query(Show).options(joinedload(Show.genres))\
        .filter(Show.cast_members.ilike(f"%{actor}%"))\
        .order_by(Show.title).limit(limit).all()
    
    return shows


@router.get("/genres", response_model=List[GenreResponse])
async def search_genres(
    q: str = Query(..., min_length=1),
    limit: int = Query(20, ge=1, le=50),
    db: Session = Depends(get_db)
):
    genres = db.query(Genre)\
        .filter(Genre.name.ilike(f"%{q}%"))\
        .order_by(Genre.name).limit(limit).all()
    
    return genres


@router.get("/suggestions")
async def get_suggestions(
    q: str = Query(..., min_length=2),
    limit: int = Query(10, ge=1, le=20),
    db: Session = Depends(get_db)
):
    shows = db.query(Show.id, Show.title, Show.show_type)\
        .filter(Show.title.ilike(f"%{q}%"))\
        .order_by(Show.title).limit(limit).all()
    
    genres = db.query(Genre.id, Genre.name)\
        .filter(Genre.name.ilike(f"%{q}%"))\
        .order_by(Genre.name).limit(5).all()
    
    return {
        "query": q,
        "shows": [{"id": s[0], "title": s[1], "type": s[2]} for s in shows],
        "genres": [{"id": g[0], "name": g[1]} for g in genres]
    }
