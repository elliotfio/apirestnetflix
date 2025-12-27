import pytest


class TestSearch:
    
    def test_advanced_search_by_title(self, client, test_show):
        response = client.get("/api/search/shows?title=Test")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert "Test" in data[0]["title"]

    def test_advanced_search_by_director(self, client, test_show):
        response = client.get("/api/search/shows?director=Test Director")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_advanced_search_by_year_range(self, client, test_show):
        response = client.get("/api/search/shows?year_from=2020&year_to=2025")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_advanced_search_by_type(self, client, test_show):
        response = client.get("/api/search/shows?show_type=Movie")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert data[0]["show_type"] == "Movie"

    def test_search_by_year(self, client, test_show):
        response = client.get("/api/search/by-year/2023")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_search_by_country(self, client, test_show):
        response = client.get("/api/search/by-country/United States")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_search_by_rating(self, client, test_show):
        response = client.get("/api/search/by-rating/PG-13")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_search_by_director(self, client, test_show):
        response = client.get("/api/search/by-director/Test Director")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_search_by_actor(self, client, test_show):
        response = client.get("/api/search/by-actor/Actor 1")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1

    def test_search_genres(self, client, test_genre):
        response = client.get("/api/search/genres?q=Action")
        assert response.status_code == 200
        data = response.json()
        assert len(data) == 1
        assert data[0]["name"] == "Action"

    def test_search_suggestions(self, client, test_show, test_genre):
        response = client.get("/api/search/suggestions?q=Test")
        assert response.status_code == 200
        data = response.json()
        assert "shows" in data
        assert "genres" in data
        assert len(data["shows"]) >= 1

    def test_search_no_results(self, client):
        response = client.get("/api/search/shows?title=NonExistentShow12345")
        assert response.status_code == 200
        assert response.json() == []


class TestUsers:
    
    def test_get_users_admin_only(self, client, admin_auth_headers, test_user):
        response = client.get("/api/users/", headers=admin_auth_headers)
        assert response.status_code == 200
        data = response.json()
        assert len(data) >= 1

    def test_get_users_forbidden_for_normal_user(self, client, auth_headers):
        response = client.get("/api/users/", headers=auth_headers)
        assert response.status_code == 403

    def test_get_own_profile(self, client, auth_headers, test_user):
        response = client.get(f"/api/users/{test_user.id}", headers=auth_headers)
        assert response.status_code == 200
        assert response.json()["username"] == "testuser"

    def test_update_own_profile(self, client, auth_headers, test_user):
        response = client.put(
            f"/api/users/{test_user.id}",
            headers=auth_headers,
            json={"username": "updateduser"}
        )
        assert response.status_code == 200
        assert response.json()["username"] == "updateduser"

    def test_cannot_view_other_profile(self, client, auth_headers, admin_user):
        response = client.get(f"/api/users/{admin_user.id}", headers=auth_headers)
        assert response.status_code == 403

    def test_admin_can_delete_user(self, client, admin_auth_headers, test_user):
        response = client.delete(
            f"/api/users/{test_user.id}",
            headers=admin_auth_headers
        )
        assert response.status_code == 200
        assert response.json()["success"] == True

    def test_admin_cannot_delete_self(self, client, admin_auth_headers, admin_user):
        response = client.delete(
            f"/api/users/{admin_user.id}",
            headers=admin_auth_headers
        )
        assert response.status_code == 400
