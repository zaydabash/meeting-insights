"""
ActionItem model for tracking tasks from meetings.
"""
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Enum, Date
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import enum

from app.core.database import Base


class ActionItemStatus(str, enum.Enum):
    """Action item status enumeration."""
    OPEN = "open"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class ActionItem(Base):
    """ActionItem model."""
    
    __tablename__ = "action_items"
    
    id = Column(Integer, primary_key=True, index=True)
    meeting_id = Column(Integer, ForeignKey("meetings.id"), nullable=False, index=True)
    description = Column(String, nullable=False)
    assignee_user_id = Column(Integer, ForeignKey("users.id"), nullable=True, index=True)
    status = Column(Enum(ActionItemStatus), default=ActionItemStatus.OPEN, nullable=False)
    due_date = Column(Date, nullable=True)
    priority = Column(String, nullable=True)  # e.g., "high", "medium", "low"
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relationships
    meeting = relationship("Meeting", back_populates="action_items")
    assignee = relationship("User", back_populates="assigned_action_items", foreign_keys=[assignee_user_id])

