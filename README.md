# Meeting Insights - B2B SaaS Platform

A production-quality B2B SaaS application for extracting insights from meeting transcripts.

## Architecture

- **Backend**: FastAPI + PostgreSQL + NLP/LLM processing
- **Web Admin**: React + TypeScript + Vite
- **iOS App**: Swift + SwiftUI

## Quick Start

### Backend Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env with your database URL and API keys
uvicorn app.main:app --reload
```

See [backend/README.md](backend/README.md) for detailed instructions.

### Web Admin Setup

```bash
cd web-admin
npm install
cp .env.example .env
# Edit .env with your backend API URL
npm run dev
```

See [web-admin/README.md](web-admin/README.md) for detailed instructions.

### iOS App Setup

1. Open `ios-app/MeetingInsights.xcodeproj` in Xcode
2. Configure signing in Xcode
3. Update API base URL in `ios-app/MeetingInsights/Config.swift`
4. Build and run

See [ios-app/README.md](ios-app/README.md) for detailed instructions.

## Development Workflow

1. **Start PostgreSQL** (via Docker Compose or local install):
   ```bash
   cd infra
   docker-compose up -d
   ```

2. **Start backend API server**:
   ```bash
   cd backend
   source venv/bin/activate
   uvicorn app.main:app --reload
   ```

3. **Start web admin dev server**:
   ```bash
   cd web-admin
   npm run dev
   ```

4. **Open iOS app** in Xcode simulator or device

## Testing Upload Endpoint

Before integrating with the full app, test file uploads work:

```bash
# Test backend upload endpoint
curl -X POST "http://YOUR_API_URL/health/upload-test" \
  -F "file=@/path/to/test.mp3"
```

This helps verify:
- CORS configuration
- URL routing
- File field name matching
- File transfer works correctly

## Running Tests

```bash
cd backend
pytest tests/
```

## Project Structure

```
meeting-insights/
├── backend/          # FastAPI application
├── web-admin/        # React admin dashboard
├── ios-app/          # Swift iOS application
├── infra/            # Docker, deployment configs
└── README.md         # This file
```

