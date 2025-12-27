# 🎬 Netflix API

API REST complète pour gérer une base de données Netflix avec FastAPI, PostgreSQL et Docker.

![FastAPI](https://img.shields.io/badge/FastAPI-005571?style=for-the-badge&logo=fastapi)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2CA5E0?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

## 📋 Table des matières

- [Description](#-description)
- [Fonctionnalités](#-fonctionnalités)
- [Technologies](#-technologies)
- [Installation](#-installation)
  - [Avec Docker (recommandé)](#avec-docker-recommandé)
  - [Sans Docker](#sans-docker)
- [Utilisation](#-utilisation)
- [Routes API](#-routes-api)
- [Base de données](#-base-de-données)
- [Authentification](#-authentification)
- [Tests](#-tests)
- [Structure du projet](#-structure-du-projet)

---

## 📝 Description

Cette API REST permet de gérer une base de données Netflix contenant des films et séries TV. Elle offre des fonctionnalités complètes de CRUD (Create, Read, Update, Delete), une recherche avancée, et un système d'authentification JWT.

### Objectifs pédagogiques
- Base PostgreSQL normalisée avec MCD/MLD
- CRUD complet avec FastAPI
- Fonctions et triggers PL/pgSQL
- Documentation Swagger automatique
- Containerisation avec Docker

---

## ✨ Fonctionnalités

- **CRUD complet** pour les shows (films/séries) et genres
- **Recherche avancée** par titre, réalisateur, acteur, pays, année, genre
- **Authentification JWT** avec gestion des utilisateurs
- **Statistiques** par genre
- **Documentation Swagger** automatique
- **Logs d'audit** automatiques via triggers
- **Validation** des données avec Pydantic

---

## 🛠 Technologies

| Technologie | Version | Description |
|-------------|---------|-------------|
| Python | 3.11+ | Langage de programmation |
| FastAPI | 0.104+ | Framework web moderne |
| PostgreSQL | 15+ | Base de données relationnelle |
| SQLAlchemy | 2.0+ | ORM Python |
| Pydantic | 2.5+ | Validation des données |
| Docker | 24+ | Containerisation |
| pytest | 7.4+ | Framework de tests |

---

## 🚀 Installation

### Prérequis

- **Docker** et **Docker Compose** (recommandé)
- Ou **Python 3.11+** et **PostgreSQL 15+**

### Avec Docker (recommandé)

1. **Cloner le projet**
```bash
git clone <url-du-repo>
cd APIREST
```

2. **Lancer les conteneurs**
```bash
docker-compose up -d --build
```

3. **Vérifier que les services sont lancés**
```bash
docker-compose ps
```

4. **Accéder à l'API**
- API : http://localhost:8000
- Documentation Swagger : http://localhost:8000/docs
- Documentation ReDoc : http://localhost:8000/redoc

5. **(Optionnel) Lancer PgAdmin**
```bash
docker-compose --profile tools up -d pgadmin
```
- PgAdmin : http://localhost:5050
- Email : admin@netflix-api.com
- Mot de passe : admin123

### Sans Docker

1. **Créer un environnement virtuel**
```bash
python -m venv venv
source venv/bin/activate  # Linux/Mac
# ou
venv\Scripts\activate  # Windows
```

2. **Installer les dépendances**
```bash
pip install -r requirements.txt
```

3. **Configurer PostgreSQL**
```bash
# Créer la base de données
psql -U postgres
CREATE DATABASE netflix_db;
CREATE USER netflix_user WITH PASSWORD 'netflix_password';
GRANT ALL PRIVILEGES ON DATABASE netflix_db TO netflix_user;
\q

# Initialiser la base
psql -U netflix_user -d netflix_db -f sql/full_init.sql
```

4. **Configurer les variables d'environnement**
```bash
cp env.example .env
# Modifier .env selon votre configuration
```

5. **Lancer l'API**
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

---

## 📖 Utilisation

### Utilisateur admin par défaut

| Champ | Valeur |
|-------|--------|
| Username | `admin` |
| Password | `admin123` |
| Email | admin@netflix-api.com |

### Exemple d'utilisation avec cURL

**1. Se connecter et obtenir un token**
```bash
curl -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin&password=admin123"
```

**2. Lister les shows**
```bash
curl -X GET "http://localhost:8000/api/shows/"
```

**3. Créer un show (authentifié)**
```bash
curl -X POST "http://localhost:8000/api/shows/" \
  -H "Authorization: Bearer <votre_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Breaking Bad",
    "show_type": "TV Show",
    "director": "Vince Gilligan",
    "release_year": 2008
  }'
```

**4. Rechercher des shows**
```bash
curl -X GET "http://localhost:8000/api/search/?q=stranger"
```

---

## 🔗 Routes API

### 🔐 Authentification (`/api/auth`)

| Méthode | Route | Description | Auth |
|---------|-------|-------------|------|
| POST | `/register` | Créer un compte | ❌ |
| POST | `/login` | Se connecter (form) | ❌ |
| POST | `/login/json` | Se connecter (JSON) | ❌ |
| GET | `/me` | Profil utilisateur | ✅ |
| POST | `/logout` | Se déconnecter | ✅ |

### 🎬 Shows (`/api/shows`)

| Méthode | Route | Description | Auth |
|---------|-------|-------------|------|
| GET | `/` | Lister les shows | ❌ |
| GET | `/count` | Compter les shows | ❌ |
| GET | `/movies` | Lister les films | ❌ |
| GET | `/tv-shows` | Lister les séries | ❌ |
| GET | `/recent` | Shows récents | ❌ |
| GET | `/{id}` | Détails d'un show | ❌ |
| POST | `/` | Créer un show | ✅ |
| PUT | `/{id}` | Modifier un show | ✅ |
| PATCH | `/{id}` | Modifier partiellement | ✅ |
| DELETE | `/{id}` | Supprimer un show | ✅ |
| POST | `/{id}/genres/{genre_id}` | Ajouter un genre | ✅ |
| DELETE | `/{id}/genres/{genre_id}` | Retirer un genre | ✅ |

### 🏷️ Genres (`/api/genres`)

| Méthode | Route | Description | Auth |
|---------|-------|-------------|------|
| GET | `/` | Lister les genres | ❌ |
| GET | `/statistics` | Statistiques | ❌ |
| GET | `/{id}` | Détails d'un genre | ❌ |
| GET | `/{id}/shows` | Shows d'un genre | ❌ |
| GET | `/name/{name}/shows` | Shows par nom de genre | ❌ |
| POST | `/` | Créer un genre | ✅ |
| PUT | `/{id}` | Modifier un genre | ✅ |
| DELETE | `/{id}` | Supprimer un genre | ✅ |

### 🔍 Recherche (`/api/search`)

| Méthode | Route | Description |
|---------|-------|-------------|
| GET | `/?q=` | Recherche globale |
| GET | `/shows` | Recherche avancée |
| GET | `/by-year/{year}` | Par année |
| GET | `/by-country/{country}` | Par pays |
| GET | `/by-rating/{rating}` | Par classification |
| GET | `/by-director/{director}` | Par réalisateur |
| GET | `/by-actor/{actor}` | Par acteur |
| GET | `/genres?q=` | Recherche de genres |
| GET | `/suggestions?q=` | Suggestions |

### 👥 Utilisateurs (`/api/users`)

| Méthode | Route | Description | Auth |
|---------|-------|-------------|------|
| GET | `/` | Lister les utilisateurs | 👑 Admin |
| GET | `/{id}` | Détails utilisateur | ✅ |
| PUT | `/{id}` | Modifier utilisateur | ✅ |
| DELETE | `/{id}` | Supprimer utilisateur | 👑 Admin |

---

## 🗄️ Base de données

### Schéma (MCD simplifié)

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   genres    │     │ show_genres  │     │   shows     │
├─────────────┤     ├──────────────┤     ├─────────────┤
│ id (PK)     │◄────┤ genre_id(FK) │     │ id (PK)     │
│ name        │     │ show_id (FK) │────►│ title       │
│ description │     │ created_at   │     │ show_type   │
│ created_at  │     └──────────────┘     │ director    │
└─────────────┘                          │ cast_members│
                                         │ country     │
┌─────────────┐                          │ date_added  │
│   users     │                          │ release_year│
├─────────────┤                          │ rating      │
│ id (PK)     │                          │ duration    │
│ username    │                          │ description │
│ email       │     ┌──────────────┐     │ created_at  │
│ password    │     │ audit_logs   │     │ updated_at  │
│ is_active   │     ├──────────────┤     └─────────────┘
│ is_admin    │     │ id (PK)      │
│ created_at  │     │ table_name   │
│ updated_at  │     │ operation    │
└─────────────┘     │ record_id    │
                    │ old_data     │
                    │ new_data     │
                    │ changed_by   │
                    │ changed_at   │
                    └──────────────┘
```

### Fonctions PL/pgSQL

| Fonction | Description |
|----------|-------------|
| `get_show_by_id(id)` | Récupère un show avec ses genres |
| `search_shows(query, limit)` | Recherche avec scoring de pertinence |
| `add_show(...)` | Ajoute un nouveau show |
| `update_show(...)` | Met à jour un show |
| `delete_show(id)` | Supprime un show |
| `get_shows_by_genre(name)` | Shows par genre |
| `get_genre_statistics()` | Statistiques par genre |
| `add_genre_to_show(show_id, genre_id)` | Associe un genre |

### Triggers

| Trigger | Table | Description |
|---------|-------|-------------|
| `trg_audit_shows` | shows | Log des modifications |
| `trg_audit_genres` | genres | Log des modifications |
| `trg_update_shows_timestamp` | shows | MAJ auto de updated_at |
| `trg_update_users_timestamp` | users | MAJ auto de updated_at |
| `trg_normalize_show` | shows | Normalise titre/type |
| `trg_validate_release_year` | shows | Valide l'année |

---

## 🔒 Authentification

L'API utilise des **tokens JWT** (JSON Web Tokens).

### Obtenir un token

```bash
POST /api/auth/login
Content-Type: application/x-www-form-urlencoded

username=admin&password=admin123
```

### Utiliser le token

```bash
GET /api/shows/
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Configuration

| Variable | Défaut | Description |
|----------|--------|-------------|
| `SECRET_KEY` | ... | Clé secrète JWT |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | 60 | Durée de validité |

---

## 🧪 Tests

### Lancer les tests

```bash
# Tous les tests
pytest

# Avec couverture
pytest --cov=app

# Tests spécifiques
pytest tests/test_shows.py
pytest tests/test_auth.py -v
```

### Structure des tests

```
tests/
├── conftest.py      # Fixtures et configuration
├── test_auth.py     # Tests authentification
├── test_shows.py    # Tests CRUD shows
├── test_genres.py   # Tests CRUD genres
└── test_search.py   # Tests recherche + users
```

---

## 📁 Structure du projet

```
APIREST/
│
├── app/                          # Application FastAPI
│   ├── __init__.py
│   ├── main.py                   # Point d'entrée
│   ├── database.py               # Configuration DB
│   ├── models.py                 # Modèles SQLAlchemy
│   ├── schemas.py                # Schémas Pydantic
│   ├── auth.py                   # Authentification JWT
│   ├── crud/                     # Routes CRUD
│   │   ├── __init__.py
│   │   ├── auth_routes.py
│   │   ├── user_routes.py
│   │   ├── show_routes.py
│   │   ├── genre_routes.py
│   │   └── search_routes.py
│   └── utils/
│       └── __init__.py
│
├── sql/                          # Scripts SQL
│   ├── schema.sql                # Création tables
│   ├── functions.sql             # Fonctions PL/pgSQL
│   ├── triggers.sql              # Triggers
│   ├── data.sql                  # Données initiales
│   └── full_init.sql             # Script complet
│
├── tests/                        # Tests pytest
│   ├── __init__.py
│   ├── conftest.py
│   ├── test_auth.py
│   ├── test_shows.py
│   ├── test_genres.py
│   └── test_search.py
│
├── Dockerfile                    # Image Docker
├── docker-compose.yml            # Orchestration
├── .dockerignore
├── requirements.txt              # Dépendances Python
├── pytest.ini                    # Configuration pytest
├── env.example                   # Variables d'environnement
└── README.md                     # Documentation
```

---

## 📊 Codes HTTP

| Code | Signification |
|------|---------------|
| 200 | Requête OK |
| 201 | Ressource créée |
| 400 | Mauvaise requête |
| 401 | Non authentifié |
| 403 | Accès interdit |
| 404 | Ressource non trouvée |
| 422 | Erreur de validation |
| 500 | Erreur serveur |

---

## 🐳 Commandes Docker utiles

```bash
# Démarrer les services
docker-compose up -d

# Voir les logs
docker-compose logs -f api
docker-compose logs -f db

# Arrêter les services
docker-compose down

# Rebuild après modifications
docker-compose up -d --build

# Accéder au conteneur PostgreSQL
docker exec -it netflix_db psql -U netflix_user -d netflix_db

# Réinitialiser la base de données
docker-compose down -v
docker-compose up -d
```

## 👥 Auteur

Projet réalisé dans le cadre du cours IPSSI - API REST

---


