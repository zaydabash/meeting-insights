"""
Pydantic schemas for meeting endpoints.
"""
from datetime import datetime, date
from typing import Optional, List
from pydantic import BaseModel


class ActionItemBase(BaseModel):
    """Base action item schema."""
    description: str
    assignee_user_id: Optional[int] = None
    status: str = "open"
    due_date: Optional[date] = None
    priority: Optional[str] = None


class ActionItemCreate(ActionItemBase):
    """Action item creation schema."""
    pass


class ActionItemResponse(ActionItemBase):
    """Action item response schema."""
    id: int
    meeting_id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


class DecisionBase(BaseModel):
    """Base decision schema."""
    description: str


class DecisionCreate(DecisionBase):
    """Decision creation schema."""
    pass


class DecisionResponse(DecisionBase):
    """Decision response schema."""
    id: int
    meeting_id: int
    created_at: datetime
    
    class Config:
        from_attributes = True


class MeetingBase(BaseModel):
    """Base meeting schema."""
    title: Optional[str] = None


class MeetingCreate(MeetingBase):
    """Meeting creation schema."""
    transcript_text: Optional[str] = None


class MeetingResponse(MeetingBase):
    """Meeting response schema."""
    id: int
    org_id: int
    owner_user_id: int
    summary: Optional[str] = None
    sentiment_label: Optional[str] = None
    sentiment_score: Optional[float] = None
    status: str
    created_at: datetime
    processed_at: Optional[datetime] = None
    action_items: List[ActionItemResponse] = []
    decisions: List[DecisionResponse] = []
    
    class Config:
        from_attributes = True


class MeetingListResponse(BaseModel):
    """Paginated meeting list response."""
    meetings: List[MeetingResponse]
    total: int
    page: int
    page_size: int


class ActionItemUpdate(BaseModel):
    """Action item update schema."""
    description: Optional[str] = None
    assignee_user_id: Optional[int] = None
    status: Optional[str] = None
    due_date: Optional[date] = None
    priority: Optional[str] = None

