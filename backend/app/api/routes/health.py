"""
Health check and upload test endpoints.
"""
import logging
from fastapi import APIRouter, File, UploadFile

logger = logging.getLogger(__name__)

router = APIRouter()


@router.get("/")
async def health_check():
    """Basic health check endpoint."""
    return {"status": "healthy"}


@router.post("/upload-test")
async def upload_test(file: UploadFile = File(...)):
    """
    Minimal upload test endpoint to verify file upload works.
    This helps debug CORS, URL, field name, and file transfer issues.
    """
    logger.info(f"Received file: {file.filename}, content_type={file.content_type}")
    
    size = 0
    chunk_count = 0
    
    try:
        while chunk := await file.read(1024 * 1024):  # Read in 1MB chunks
            size += len(chunk)
            chunk_count += 1
        
        logger.info(f"File upload complete: {file.filename}, size={size} bytes, chunks={chunk_count}")
        
        return {
            "filename": file.filename,
            "content_type": file.content_type,
            "size": size,
            "chunks": chunk_count,
            "status": "success"
        }
    except Exception as e:
        logger.error(f"Upload test failed: {str(e)}", exc_info=True)
        return {
            "status": "error",
            "error": str(e)
        }

