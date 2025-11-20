# GitHub Setup Instructions

## Before Pushing to GitHub

### 1. Verify .env files are ignored
```bash
git status | grep .env
# Should show nothing (files are ignored)
```

### 2. Create .env.example files (already created)
- `backend/.env.example` - Template for backend environment variables
- `web-admin/.env.example` - Template for web admin environment variables

### 3. Initial Commit
```bash
# Add all files (except those in .gitignore)
git add .

# Check what will be committed
git status

# Create initial commit
git commit -m "Initial commit: Meeting Insights B2B SaaS platform

- FastAPI backend with PostgreSQL
- React + TypeScript web admin dashboard
- SwiftUI iOS app
- Multi-tenant architecture
- NLP/LLM integration for meeting insights"

# Add remote repository
git remote add origin https://github.com/YOUR_USERNAME/meeting-insights.git

# Push to GitHub
git branch -M main
git push -u origin main
```

### 4. Important: Never Commit These Files
- `.env` files (contain secrets)
- `venv/` or `node_modules/` (dependencies)
- `__pycache__/` (Python cache)
- `backend/uploads/` (user uploads)
- Database files (`.db`, `.sqlite`)

### 5. Repository Settings on GitHub
1. Go to repository Settings → Secrets and variables → Actions
2. Add repository secrets if needed:
   - `OPENAI_API_KEY` (for CI/CD if needed)
   - `SECRET_KEY` (for CI/CD if needed)

### 6. Add README badges (optional)
Add to main README.md:
```markdown
![CI](https://github.com/YOUR_USERNAME/meeting-insights/workflows/CI/badge.svg)
```

## Security Checklist
- `.env` files in `.gitignore`
- `.env.example` files created (without secrets)
- No API keys in code
- No passwords in code
- Database credentials only in `.env` (not committed)

## What Gets Committed
- Source code (Python, TypeScript, Swift)
- Configuration files (package.json, requirements.txt)
- Documentation (README.md, SETUP.md)
- CI/CD workflows (.github/workflows/)
- Example environment files (.env.example)
