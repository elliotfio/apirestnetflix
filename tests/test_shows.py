import pytest


class TestShows:
    
    def test_get_shows_empty(self, client):
        response = client.get("/api/shows/")
        assert response.status_code == 200
        assert response.json() == []

    def test_get_shows_with_data(self, client, test_show):
        response = client.get("/api/shows/")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert data[0]["title"] == "Test Movie"

    def test_get_show_by_id(self, client, test_show):
        response = client.get(f"/api/shows/{test_show.id}")
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "Test Movie"
        assert data["show_type"] == "Movie"

    def test_get_show_not_found(self, client):
        response = client.get("/api/shows/9999")
        assert response.status_code == 404

    def test_create_show(self, client, auth_headers):
        response = client.post(
            "/api/shows/",
            headers=auth_headers,
            json={
                "title": "New Movie",
                "show_type": "Movie",
                "director": "John Doe",
                "release_year": 2024,
                "rating": "R",
                "duration": "150 min",
                "description": "A new action movie"
            }
        )
        assert response.status_code == 201
        data = response.json()
        assert data["title"] == "New Movie"
        assert data["show_type"] == "Movie"
        assert "id" in data

    def test_create_show_unauthorized(self, client):
        response = client.post(
            "/api/shows/",
            json={
                "title": "New Movie",
                "show_type": "Movie"
            }
        )
        assert response.status_code == 401

    def test_create_show_invalid_type(self, client, auth_headers):
        response = client.post(
            "/api/shows/",
            headers=auth_headers,
            json={
                "title": "New Show",
                "show_type": "Invalid Type"
            }
        )
        assert response.status_code == 422

    def test_update_show(self, client, auth_headers, test_show):
        response = client.put(
            f"/api/shows/{test_show.id}",
            headers=auth_headers,
            json={
                "title": "Updated Movie Title",
                "rating": "R"
            }
        )
        assert response.status_code == 200
        data = response.json()
        assert data["title"] == "Updated Movie Title"
        assert data["rating"] == "R"

    def test_update_show_not_found(self, client, auth_headers):
        response = client.put(
            "/api/shows/9999",
            headers=auth_headers,
            json={"title": "New Title"}
        )
        assert response.status_code == 404

    def test_delete_show(self, client, auth_headers, test_show):
        response = client.delete(
            f"/api/shows/{test_show.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        assert response.json()["success"] == True
        
        response = client.get(f"/api/shows/{test_show.id}")
        assert response.status_code == 404

    def test_delete_show_unauthorized(self, client, test_show):
        response = client.delete(f"/api/shows/{test_show.id}")
        assert response.status_code == 401

    def test_get_movies(self, client, test_show):
        response = client.get("/api/shows/movies")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert data[0]["show_type"] == "Movie"

    def test_get_tv_shows(self, client, test_show):
        response = client.get("/api/shows/tv-shows")
        assert response.status_code == 200
        assert len(response.json()) == 0

    def test_filter_by_country(self, client, test_show):
        response = client.get("/api/shows/?country=United")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_filter_by_year(self, client, test_show):
        response = client.get("/api/shows/?year=2023")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_count_shows(self, client, test_show):
        response = client.get("/api/shows/count")
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 1
