"""
Meeting routes for creating, listing, and managing meetings.
"""
import logging
import os
from datetime import datetime
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, status, File, UploadFile, BackgroundTasks, Form
from sqlalchemy.orm import Session
from sqlalchemy import desc

from app.core.database import get_db
from app.core.dependencies import get_current_user, get_current_user_org
from app.models.user import User
from app.models.meeting import Meeting, MeetingStatus, SentimentLabel
from app.models.action_item import ActionItem, ActionItemStatus
from app.models.decision import Decision
from app.schemas.meeting import (
    MeetingCreate, MeetingResponse, MeetingListResponse,
    ActionItemUpdate, ActionItemResponse, DecisionResponse
)
from app.nlp.meeting_insights import extract_insights

logger = logging.getLogger(__name__)

router = APIRouter()

# Directory for storing uploaded audio files
UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)


async def process_meeting_transcript(meeting_id: int, transcript: str, db: Session):
    """Background task to process meeting transcript and extract insights."""
    try:
        logger.info(f"Processing meeting {meeting_id}")
        
        # Update status to processing
        meeting = db.query(Meeting).filter(Meeting.id == meeting_id).first()
        if not meeting:
            logger.error(f"Meeting {meeting_id} not found")
            return
        
        meeting.status = MeetingStatus.PROCESSING
        db.commit()
        
        # Extract insights
        insights = await extract_insights(transcript)
        
        # Update meeting with insights
        meeting.summary = insights.get("summary")
        
        # Set sentiment
        sentiment_data = insights.get("sentiment", {})
        sentiment_label_str = sentiment_data.get("label", "neutral").lower()
        if sentiment_label_str == "positive":
            meeting.sentiment_label = SentimentLabel.POSITIVE
        elif sentiment_label_str == "negative":
            meeting.sentiment_label = SentimentLabel.NEGATIVE
        else:
            meeting.sentiment_label = SentimentLabel.NEUTRAL
        meeting.sentiment_score = sentiment_data.get("score", 0.0)
        
        # Create action items
        for ai_data in insights.get("action_items", []):
            action_item = ActionItem(
                meeting_id=meeting_id,
                description=ai_data.get("description", ""),
                status=ActionItemStatus.OPEN,
                priority=ai_data.get("priority", "medium")
            )
            # Try to find assignee by name/email (simplified - would need user lookup)
            # For now, leave assignee_user_id as None
            db.add(action_item)
        
        # Create decisions
        for decision_text in insights.get("decisions", []):
            decision = Decision(
                meeting_id=meeting_id,
                description=decision_text
            )
            db.add(decision)
        
        meeting.status = MeetingStatus.COMPLETED
        meeting.processed_at = datetime.utcnow()
        db.commit()
        
        logger.info(f"Successfully processed meeting {meeting_id}")
        
    except Exception as e:
        logger.error(f"Error processing meeting {meeting_id}: {str(e)}", exc_info=True)
        meeting = db.query(Meeting).filter(Meeting.id == meeting_id).first()
        if meeting:
            meeting.status = MeetingStatus.FAILED
            db.commit()


@router.post("", response_model=MeetingResponse, status_code=status.HTTP_201_CREATED)
async def create_meeting(
    background_tasks: BackgroundTasks,
    file: Optional[UploadFile] = File(None),
    transcript_text: Optional[str] = Form(None),
    title: Optional[str] = Form(None),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a new meeting from audio file or text transcript.
    
    Either file or transcript_text must be provided.
    """
    logger.info(f"Creating meeting for user {current_user.id}, file={file.filename if file else None}, "
                f"has_text={bool(transcript_text)}")
    
    org_id = current_user.org_id
    
    # Determine transcript source
    transcript = None
    transcript_path = None
    
    if file:
        logger.info(f"Received file: {file.filename}, content_type={file.content_type}")
        
        # Save file temporarily
        file_path = os.path.join(UPLOAD_DIR, f"{current_user.id}_{file.filename}")
        with open(file_path, "wb") as f:
            content = await file.read()
            f.write(content)
        
        transcript_path = file_path
        logger.info(f"Saved file to {file_path}, size={len(content)} bytes")
        
        # TODO: Add audio transcription here (e.g., using Whisper API)
        # For now, if no transcript_text provided, we'll need to transcribe
        # For MVP, assume transcript_text is provided or file contains text
        if not transcript_text:
            # Placeholder: in production, use Whisper or similar
            transcript = f"[Audio file uploaded: {file.filename}. Transcription not implemented yet.]"
        else:
            transcript = transcript_text
    
    elif transcript_text:
        transcript = transcript_text
    else:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Either file or transcript_text must be provided"
        )
    
    # Create meeting record
    meeting = Meeting(
        org_id=org_id,
        owner_user_id=current_user.id,
        title=title or f"Meeting {datetime.now().strftime('%Y-%m-%d %H:%M')}",
        raw_transcript=transcript,
        raw_transcript_path=transcript_path,
        status=MeetingStatus.PENDING
    )
    db.add(meeting)
    db.commit()
    db.refresh(meeting)
    
    logger.info(f"Created meeting {meeting.id}, starting background processing")
    
    # Start background processing
    background_tasks.add_task(process_meeting_transcript, meeting.id, transcript, db)
    
    return MeetingResponse(
        id=meeting.id,
        org_id=meeting.org_id,
        owner_user_id=meeting.owner_user_id,
        title=meeting.title,
        summary=meeting.summary,
        sentiment_label=meeting.sentiment_label.value if meeting.sentiment_label else None,
        sentiment_score=meeting.sentiment_score,
        status=meeting.status.value,
        created_at=meeting.created_at,
        processed_at=meeting.processed_at,
        action_items=[],
        decisions=[]
    )


@router.get("", response_model=MeetingListResponse)
async def list_meetings(
    page: int = 1,
    page_size: int = 20,
    current_user: User = Depends(get_current_user),
    org_id: int = Depends(get_current_user_org),
    db: Session = Depends(get_db)
):
    """List meetings for the current user's organization."""
    # Ensure user can only see their org's meetings
    query = db.query(Meeting).filter(Meeting.org_id == org_id)
    
    # Order by created_at descending
    query = query.order_by(desc(Meeting.created_at))
    
    # Pagination
    total = query.count()
    meetings = query.offset((page - 1) * page_size).limit(page_size).all()
    
    return MeetingListResponse(
        meetings=[
            MeetingResponse(
                id=m.id,
                org_id=m.org_id,
                owner_user_id=m.owner_user_id,
                title=m.title,
                summary=m.summary,
                sentiment_label=m.sentiment_label.value if m.sentiment_label else None,
                sentiment_score=m.sentiment_score,
                status=m.status.value,
                created_at=m.created_at,
                processed_at=m.processed_at,
                action_items=[
                    ActionItemResponse(
                        id=ai.id,
                        meeting_id=ai.meeting_id,
                        description=ai.description,
                        assignee_user_id=ai.assignee_user_id,
                        status=ai.status.value,
                        due_date=ai.due_date,
                        priority=ai.priority,
                        created_at=ai.created_at
                    )
                    for ai in m.action_items
                ],
                decisions=[
                    DecisionResponse(
                        id=d.id,
                        meeting_id=d.meeting_id,
                        description=d.description,
                        created_at=d.created_at
                    )
                    for d in m.decisions
                ]
            )
            for m in meetings
        ],
        total=total,
        page=page,
        page_size=page_size
    )


@router.get("/{meeting_id}", response_model=MeetingResponse)
async def get_meeting(
    meeting_id: int,
    current_user: User = Depends(get_current_user),
    org_id: int = Depends(get_current_user_org),
    db: Session = Depends(get_db)
):
    """Get a specific meeting by ID."""
    meeting = db.query(Meeting).filter(
        Meeting.id == meeting_id,
        Meeting.org_id == org_id
    ).first()
    
    if not meeting:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Meeting not found"
        )
    
    return MeetingResponse(
        id=meeting.id,
        org_id=meeting.org_id,
        owner_user_id=meeting.owner_user_id,
        title=meeting.title,
        summary=meeting.summary,
        sentiment_label=meeting.sentiment_label.value if meeting.sentiment_label else None,
        sentiment_score=meeting.sentiment_score,
        status=meeting.status.value,
        created_at=meeting.created_at,
        processed_at=meeting.processed_at,
        action_items=[
            ActionItemResponse(
                id=ai.id,
                meeting_id=ai.meeting_id,
                description=ai.description,
                assignee_user_id=ai.assignee_user_id,
                status=ai.status.value,
                due_date=ai.due_date,
                priority=ai.priority,
                created_at=ai.created_at
            )
            for ai in meeting.action_items
        ],
        decisions=[
            DecisionResponse(
                id=d.id,
                meeting_id=d.meeting_id,
                description=d.description,
                created_at=d.created_at
            )
            for d in meeting.decisions
        ]
    )


@router.patch("/{meeting_id}/action-items/{item_id}", response_model=ActionItemResponse)
async def update_action_item(
    meeting_id: int,
    item_id: int,
    update: ActionItemUpdate,
    current_user: User = Depends(get_current_user),
    org_id: int = Depends(get_current_user_org),
    db: Session = Depends(get_db)
):
    """Update an action item."""
    # Verify meeting belongs to org
    meeting = db.query(Meeting).filter(
        Meeting.id == meeting_id,
        Meeting.org_id == org_id
    ).first()
    
    if not meeting:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Meeting not found"
        )
    
    # Find action item
    action_item = db.query(ActionItem).filter(
        ActionItem.id == item_id,
        ActionItem.meeting_id == meeting_id
    ).first()
    
    if not action_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Action item not found"
        )
    
    # Update fields
    if update.description is not None:
        action_item.description = update.description
    if update.assignee_user_id is not None:
        action_item.assignee_user_id = update.assignee_user_id
    if update.status is not None:
        action_item.status = ActionItemStatus(update.status)
    if update.due_date is not None:
        action_item.due_date = update.due_date
    if update.priority is not None:
        action_item.priority = update.priority
    
    db.commit()
    db.refresh(action_item)
    
    return ActionItemResponse(
        id=action_item.id,
        meeting_id=action_item.meeting_id,
        description=action_item.description,
        assignee_user_id=action_item.assignee_user_id,
        status=action_item.status.value,
        due_date=action_item.due_date,
        priority=action_item.priority,
        created_at=action_item.created_at
    )

