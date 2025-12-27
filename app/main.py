from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import RedirectResponse

from .crud import show_routes, genre_routes, search_routes, user_routes, auth_routes

app = FastAPI(
    title="Netflix API",
    description="""
## API REST pour gérer une base de données Netflix

### Fonctionnalités:
- **Shows**: CRUD complet pour les films et séries
- **Genres**: Gestion des genres et associations
- **Recherche**: Recherche avancée par titre, acteur, réalisateur
- **Authentification**: JWT avec gestion des utilisateurs

### Authentification:
1. Créez un compte via `/api/auth/register`
2. Connectez-vous via `/api/auth/login`
3. Utilisez le token dans l'en-tête `Authorization: Bearer <token>`

### Compte admin:
- Username: `admin`
- Password: `admin123`
    """,
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_routes.router, prefix="/api/auth", tags=["Authentification"])
app.include_router(user_routes.router, prefix="/api/users", tags=["Utilisateurs"])
app.include_router(show_routes.router, prefix="/api/shows", tags=["Shows"])
app.include_router(genre_routes.router, prefix="/api/genres", tags=["Genres"])
app.include_router(search_routes.router, prefix="/api/search", tags=["Recherche"])


@app.get("/", include_in_schema=False)
async def root():
    return RedirectResponse(url="/docs")


@app.get("/api", tags=["API Info"])
async def api_info():
    return {
        "name": "Netflix API",
        "version": "1.0.0",
        "documentation": "/docs",
        "endpoints": {
            "auth": "/api/auth",
            "users": "/api/users",
            "shows": "/api/shows",
            "genres": "/api/genres",
            "search": "/api/search"
        }
    }


@app.get("/api/health", tags=["API Info"])
async def health_check():
    return {"status": "healthy"}
