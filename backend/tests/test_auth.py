"""
Basic tests for authentication endpoints.
"""
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health_check():
    """Test health check endpoint."""
    response = client.get("/health/")
    assert response.status_code == 200
    assert response.json() == {"status": "healthy"}


def test_signup():
    """Test user signup."""
    response = client.post(
        "/auth/signup",
        json={
            "email": "test@example.com",
            "password": "testpassword123",
            "org_name": "Test Org"
        }
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert "user" in data
    assert data["user"]["email"] == "test@example.com"


def test_login():
    """Test user login."""
    # First signup
    client.post(
        "/auth/signup",
        json={
            "email": "login@example.com",
            "password": "testpassword123"
        }
    )
    
    # Then login
    response = client.post(
        "/auth/login",
        json={
            "email": "login@example.com",
            "password": "testpassword123"
        }
    )
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data


def test_upload_test_endpoint():
    """Test the upload test endpoint."""
    # Create a dummy file
    files = {
        "file": ("test.txt", b"test content", "text/plain")
    }
    response = client.post("/health/upload-test", files=files)
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "success"
    assert data["filename"] == "test.txt"
    assert data["size"] == len(b"test content")

