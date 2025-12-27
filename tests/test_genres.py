import pytest


class TestGenres:
    
    def test_get_genres_empty(self, client):
        response = client.get("/api/genres/")
        assert response.status_code == 200
        assert response.json() == []

    def test_get_genres_with_data(self, client, test_genre):
        response = client.get("/api/genres/")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert data[0]["name"] == "Action"

    def test_get_genre_by_id(self, client, test_genre):
        response = client.get(f"/api/genres/{test_genre.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["name"] == "Action"
        assert data["description"] == "Films et séries d'action"

    def test_get_genre_not_found(self, client):
        response = client.get("/api/genres/9999")
        assert response.status_code == 404

    def test_create_genre(self, client, auth_headers):
        response = client.post(
            "/api/genres/",
            headers=auth_headers,
            json={
                "name": "Comedy",
                "description": "Contenus humoristiques"
            }
        )
        assert response.status_code == 201
        data = response.json()
        assert data["name"] == "Comedy"
        assert "id" in data

    def test_create_genre_unauthorized(self, client):
        response = client.post(
            "/api/genres/",
            json={"name": "Comedy"}
        )
        assert response.status_code == 401

    def test_create_genre_duplicate(self, client, auth_headers, test_genre):
        response = client.post(
            "/api/genres/",
            headers=auth_headers,
            json={"name": "Action"}
        )
        assert response.status_code == 400
        assert "existe déjà" in response.json()["detail"]

    def test_update_genre(self, client, auth_headers, test_genre):
        response = client.put(
            f"/api/genres/{test_genre.id}",
            headers=auth_headers,
            json={
                "name": "Action Movies",
                "description": "Updated description"
            }
        )
        assert response.status_code == 200
        data = response.json()
        assert data["name"] == "Action Movies"
        assert data["description"] == "Updated description"

    def test_update_genre_not_found(self, client, auth_headers):
        response = client.put(
            "/api/genres/9999",
            headers=auth_headers,
            json={"name": "New Name"}
        )
        assert response.status_code == 404

    def test_delete_genre(self, client, auth_headers, test_genre):
        response = client.delete(
            f"/api/genres/{test_genre.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        assert response.json()["success"] == True
        
        response = client.get(f"/api/genres/{test_genre.id}")
        assert response.status_code == 404

    def test_delete_genre_unauthorized(self, client, test_genre):
        response = client.delete(f"/api/genres/{test_genre.id}")
        assert response.status_code == 401


class TestGenreShowsAssociation:
    
    def test_add_genre_to_show(self, client, auth_headers, test_show, test_genre):
        response = client.post(
            f"/api/shows/{test_show.id}/genres/{test_genre.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert len(data["genres"]) == 1
        assert data["genres"][0]["name"] == "Action"

    def test_remove_genre_from_show(self, client, auth_headers, test_show, test_genre):
        client.post(
            f"/api/shows/{test_show.id}/genres/{test_genre.id}",
            headers=auth_headers
        )
        
        response = client.delete(
            f"/api/shows/{test_show.id}/genres/{test_genre.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert len(data["genres"]) == 0
