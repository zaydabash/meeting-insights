"""
Abstract LLM client interface for meeting insights extraction.
Supports OpenAI and a mock implementation for local development.
"""
import logging
import json
from abc import ABC, abstractmethod
from typing import Dict, List, Optional
from openai import OpenAI
from app.core.config import settings

logger = logging.getLogger(__name__)


class LLMClient(ABC):
    """Abstract base class for LLM clients."""
    
    @abstractmethod
    async def extract_meeting_insights(self, transcript: str) -> Dict:
        """
        Extract insights from a meeting transcript.
        
        Returns:
            Dict with keys: summary, action_items, decisions, sentiment
        """
        pass


class OpenAILLMClient(LLMClient):
    """OpenAI implementation of LLM client."""
    
    def __init__(self):
        if not settings.OPENAI_API_KEY:
            raise ValueError("OPENAI_API_KEY not set in environment")
        self.client = OpenAI(api_key=settings.OPENAI_API_KEY)
        self.model = settings.OPENAI_MODEL
    
    async def extract_meeting_insights(self, transcript: str) -> Dict:
        """Extract insights using OpenAI API."""
        prompt = f"""Analyze the following meeting transcript and extract structured insights.

Transcript:
{transcript}

Please provide:
1. A concise summary (2-3 sentences)
2. Action items with suggested assignees and due dates
3. Key decisions made
4. Overall sentiment (positive/neutral/negative) with a score from -1 to 1

Return your response as a JSON object with this structure:
{{
    "summary": "Brief summary of the meeting",
    "action_items": [
        {{
            "description": "Task description",
            "suggested_assignee": "Name or email if mentioned",
            "suggested_due_date": "YYYY-MM-DD or null",
            "priority": "high|medium|low"
        }}
    ],
    "decisions": [
        "Decision 1",
        "Decision 2"
    ],
    "sentiment": {{
        "label": "positive|neutral|negative",
        "score": 0.5
    }}
}}"""

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": "You are a meeting analysis assistant. Always respond with valid JSON."},
                    {"role": "user", "content": prompt}
                ],
                temperature=0.3,
                response_format={"type": "json_object"}
            )
            
            content = response.choices[0].message.content
            result = json.loads(content)
            
            logger.info("Successfully extracted insights using OpenAI")
            return result
            
        except Exception as e:
            logger.error(f"OpenAI API error: {str(e)}", exc_info=True)
            raise


class MockLLMClient(LLMClient):
    """Mock LLM client for local development without API keys."""
    
    async def extract_meeting_insights(self, transcript: str) -> Dict:
        """Generate mock insights based on transcript length."""
        word_count = len(transcript.split())
        
        return {
            "summary": f"This meeting transcript contains approximately {word_count} words. Key topics were discussed and action items identified.",
            "action_items": [
                {
                    "description": "Follow up on discussed items",
                    "suggested_assignee": None,
                    "suggested_due_date": None,
                    "priority": "medium"
                }
            ],
            "decisions": [
                "Team agreed to proceed with discussed approach"
            ],
            "sentiment": {
                "label": "neutral",
                "score": 0.0
            }
        }


def get_llm_client() -> LLMClient:
    """Factory function to get the appropriate LLM client."""
    if settings.OPENAI_API_KEY:
        logger.info("Using OpenAI LLM client")
        return OpenAILLMClient()
    else:
        logger.warning("No OPENAI_API_KEY set, using mock LLM client")
        return MockLLMClient()

