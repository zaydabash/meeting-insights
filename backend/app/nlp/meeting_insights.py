"""
Meeting insights extraction pipeline.
"""
import logging
from typing import Dict
from app.nlp.llm_client import get_llm_client

logger = logging.getLogger(__name__)


async def extract_insights(transcript: str) -> Dict:
    """
    Extract structured insights from a meeting transcript.
    
    Args:
        transcript: Raw meeting transcript text
        
    Returns:
        Dict with keys: summary, action_items, decisions, sentiment
    """
    logger.info(f"Extracting insights from transcript ({len(transcript)} chars)")
    
    # Clean transcript (remove extra whitespace, etc.)
    cleaned_transcript = transcript.strip()
    
    if not cleaned_transcript:
        raise ValueError("Transcript is empty")
    
    # Get LLM client and extract insights
    llm_client = get_llm_client()
    insights = await llm_client.extract_meeting_insights(cleaned_transcript)
    
    logger.info(f"Extracted insights: {len(insights.get('action_items', []))} action items, "
                f"{len(insights.get('decisions', []))} decisions")
    
    return insights

