# Meeting Insights Web Admin

React + TypeScript admin dashboard for managing meetings and reviewing insights.

## Setup

1. **Install dependencies:**
```bash
npm install
```

2. **Configure environment:**
```bash
cp .env.example .env
# Edit .env with your backend API URL
```

3. **Start development server:**
```bash
npm run dev
```

The app will be available at the configured dev server URL (default port: 5173)

## Features

- **Authentication**: Login/signup with JWT tokens
- **Meeting List**: View all meetings with filtering and pagination
- **Meeting Details**: View full meeting insights, edit action items
- **Action Items**: Update status, description, assignees
- **Decisions**: View key decisions from meetings
- **Sentiment**: See sentiment analysis for each meeting

## Build for Production

```bash
npm run build
```

The built files will be in the `dist/` directory.

