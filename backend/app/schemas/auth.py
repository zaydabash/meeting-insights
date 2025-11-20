"""
Pydantic schemas for authentication endpoints.
"""
from pydantic import BaseModel, EmailStr


class SignupRequest(BaseModel):
    """Signup request schema."""
    email: EmailStr
    password: str
    org_name: str | None = None


class LoginRequest(BaseModel):
    """Login request schema."""
    email: EmailStr
    password: str


class UserResponse(BaseModel):
    """User response schema."""
    id: int
    email: str
    org_id: int
    role: str
    
    class Config:
        from_attributes = True


class TokenResponse(BaseModel):
    """Token response schema."""
    access_token: str
    token_type: str
    user: UserResponse

