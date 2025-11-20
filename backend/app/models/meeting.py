"""
Meeting model for storing meeting records and insights.
"""
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Float, Text, Enum
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import enum

from app.core.database import Base


class MeetingStatus(str, enum.Enum):
    """Meeting processing status."""
    PENDING = "pending"
    PROCESSING = "processing"
    COMPLETED = "completed"
    FAILED = "failed"


class SentimentLabel(str, enum.Enum):
    """Sentiment label enumeration."""
    POSITIVE = "positive"
    NEUTRAL = "neutral"
    NEGATIVE = "negative"


class Meeting(Base):
    """Meeting model."""
    
    __tablename__ = "meetings"
    
    id = Column(Integer, primary_key=True, index=True)
    org_id = Column(Integer, ForeignKey("organizations.id"), nullable=False, index=True)
    owner_user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    title = Column(String, nullable=True)
    raw_transcript = Column(Text, nullable=True)  # Store transcript text
    raw_transcript_path = Column(String, nullable=True)  # Path to audio file if stored
    summary = Column(Text, nullable=True)
    sentiment_label = Column(Enum(SentimentLabel), nullable=True)
    sentiment_score = Column(Float, nullable=True)
    status = Column(Enum(MeetingStatus), default=MeetingStatus.PENDING, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    processed_at = Column(DateTime(timezone=True), nullable=True)
    
    # Relationships
    organization = relationship("Organization", back_populates="meetings")
    owner = relationship("User", back_populates="owned_meetings", foreign_keys=[owner_user_id])
    action_items = relationship("ActionItem", back_populates="meeting", cascade="all, delete-orphan")
    decisions = relationship("Decision", back_populates="meeting", cascade="all, delete-orphan")

