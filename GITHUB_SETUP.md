# GitHub Setup Guide

Since automated GitHub repository creation requires authentication tokens that aren't available in this environment, please follow these steps to create the repository manually:

## Option 1: Using GitHub Web Interface

1. **Go to GitHub**: Visit [https://github.com/new](https://github.com/new)

2. **Fill in repository details**:
   - Repository name: `ai-notes-app`
   - Description: `AI-powered notes and todo management app with Next.js backend and Flutter frontend`
   - Public or Private: Choose as per your preference
   - ✅ Do NOT initialize with README (we already have one)

3. **Click "Create repository"**

4. **Push your local code**:
   ```bash
   cd /Users/huanju/clawd/ai-notes-app
   git remote add origin https://github.com/rossleee/ai-notes-app.git
   git branch -M main
   git push -u origin main
   ```

## Option 2: Using GitHub CLI (if installed)

If you have GitHub CLI (`gh`) installed:
```bash
cd /Users/huanju/clawd/ai-notes-app
gh repo create ai-notes-app --public --description "AI-powered notes and todo management app"
# Or for private:
gh repo create ai-notes-app --private --description "AI-powered notes and todo management app"
gh repo set-default origin
git push -u origin main
```

## After Creating Repository

### 1. Set up Supabase

1. Go to [https://supabase.com](https://supabase.com) and sign in
2. Click "New Project"
3. Fill in project details:
   - Name: `ai-notes-app`
   - Database password: Generate and save it
   - Region: Choose closest to your users
4. Wait for project to be created (~2 minutes)
5. Go to **Settings > API** to find:
   - Project URL (NEXT_PUBLIC_SUPABASE_URL)
   - anon public key (NEXT_PUBLIC_SUPABASE_ANON_KEY)
6. Go to **Settings > API > service_role** to get:
   - service_role secret (SUPABASE_SERVICE_ROLE_KEY)
7. Go to **SQL Editor** in Supabase
8. Copy and paste the contents of `supabase/schema.sql`
9. Click "Run" to execute the SQL

### 2. Set up OpenAI

1. Go to [https://platform.openai.com](https://platform.openai.com)
2. Sign in or create account
3. Go to **API Keys** section
4. Create a new API key
5. Copy the key (you won't see it again)

### 3. Configure Backend

```bash
cd backend
cp .env.example .env
```

Edit `.env` with your values:
```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
OPENAI_API_KEY=sk-your-openai-key
```

### 4. Configure Frontend

```bash
cd frontend
cp .env.example .env
```

Edit `.env` with your values:
```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
API_BASE_URL=http://localhost:3000
```

### 5. Run the Application

**Backend:**
```bash
cd backend
npm install
npm run dev
```

**Frontend (in another terminal):**
```bash
cd frontend
flutter pub get
flutter run
```

## Quick Reference

| Step | URL | What you need |
|------|-----|---------------|
| GitHub | github.com/new | Create repository |
| Supabase | supabase.com | URL, anon key, service_role key |
| OpenAI | platform.openai.com | API key |

## Project Location

Your project is located at:
```
/Users/huanju/clawd/ai-notes-app/
```

To start fresh with GitHub integration:
```bash
cd /Users/huanju/clawd/ai-notes-app
# Create GitHub repo manually, then:
git remote add origin https://github.com/rossleee/ai-notes-app.git
git push -u origin main
```
