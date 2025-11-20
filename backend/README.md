# Meeting Insights Backend

FastAPI backend for meeting transcript analysis and insights extraction.

## Setup

1. **Create virtual environment:**
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. **Install dependencies:**
```bash
pip install -r requirements.txt
```

3. **Configure environment:**
```bash
cp .env.example .env
# Edit .env with your database URL and API keys
```

4. **Set up PostgreSQL database:**
```bash
# Using Docker:
docker run -d --name meeting-insights-db \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=meeting_insights \
  -p 5432:5432 \
  postgres:15

# Or use your existing PostgreSQL instance
```

5. **Update DATABASE_URL in .env:**
```
DATABASE_URL=postgresql://postgres:postgres@YOUR_DB_HOST:5432/meeting_insights
```

6. **Run migrations (tables are auto-created on startup):**
```bash
# Tables are created automatically when the app starts
```

7. **Start the server:**
```bash
uvicorn app.main:app --reload
```

The API will be available at the configured host and port

API documentation available at `/docs` endpoint

## Testing Upload Endpoint

Test file uploads work correctly:

```bash
curl -X POST "http://YOUR_API_URL/health/upload-test" \
  -F "file=@/path/to/your/file.mp3"
```

## Environment Variables

- `DATABASE_URL`: PostgreSQL connection string
- `SECRET_KEY`: JWT secret key (change in production!)
- `OPENAI_API_KEY`: OpenAI API key for LLM processing (optional - uses mock if not set)
- `OPENAI_MODEL`: OpenAI model to use (default: gpt-4-turbo-preview)
- `CORS_ORIGINS`: Comma-separated list of allowed CORS origins

## API Endpoints

### Authentication
- `POST /auth/signup` - Create new account
- `POST /auth/login` - Login
- `GET /auth/me` - Get current user info

### Meetings
- `POST /meetings` - Create meeting (file or transcript)
- `GET /meetings` - List meetings (paginated)
- `GET /meetings/{id}` - Get meeting details
- `PATCH /meetings/{id}/action-items/{item_id}` - Update action item

### Health
- `GET /health/` - Health check
- `POST /health/upload-test` - Test file upload

## Development

Run tests:
```bash
pytest tests/
```

