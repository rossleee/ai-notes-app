# AI Notes App

A cross-platform AI-powered note-taking and todo management application.

## Features

- 🤖 **AI Classification**: Automatically categorize your notes and todos using OpenAI GPT-4o
- 📝 **Smart Notes**: Store thoughts, ideas, and general notes
- ✅ **Todo Management**: Track tasks with due dates
- 🏷️ **Auto-Tagging**: AI automatically adds relevant tags
- 📅 **Calendar View**: View todos on a calendar
- 🔄 **Real-time Sync**: Supabase for data persistence and real-time updates
- 🌐 **Cross-Platform**: Built with Flutter for iOS, Android, and Windows

## Tech Stack

- **Frontend**: Flutter
- **Backend**: Next.js API Routes
- **Database**: Supabase (PostgreSQL)
- **AI**: OpenAI GPT-4o

## Project Structure

```
ai-notes-app/
├── backend/              # Next.js backend
│   ├── app/
│   │   └── api/
│   │       ├── classify/   # AI classification endpoint
│   │       ├── notes/      # Notes CRUD endpoints
│   │       └── todos/       # Todos CRUD endpoints
│   ├── lib/
│   │   ├── openai.ts       # OpenAI client
│   │   └── supabase.ts     # Supabase client
│   └── .env.example
├── frontend/             # Flutter app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── pages/
│   │   │   ├── home_page.dart
│   │   │   ├── notes_page.dart
│   │   │   └── add_page.dart
│   │   └── services/
│   │       ├── api_service.dart
│   │       └── supabase_service.dart
│   └── .env.example
└── supabase/
    └── schema.sql         # Database schema
```

## Getting Started

### Prerequisites

- Node.js 18+
- Flutter 3.0+
- Supabase account
- OpenAI API key

### Backend Setup

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Create `.env` file from `.env.example`:
   ```bash
   cp .env.example .env
   ```

4. Fill in your environment variables:
   - `NEXT_PUBLIC_SUPABASE_URL`: Your Supabase project URL
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`: Supabase anon key
   - `SUPABASE_SERVICE_ROLE_KEY`: Supabase service role key
   - `OPENAI_API_KEY`: Your OpenAI API key

5. Run the development server:
   ```bash
   npm run dev
   ```

The API will be available at `http://localhost:3000`

### Frontend Setup

1. Navigate to the frontend directory:
   ```bash
   cd frontend
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Create `.env` file from `.env.example`:
   ```bash
   cp .env.example .env
   ```

4. Fill in your environment variables:
   - `SUPABASE_URL`: Your Supabase project URL
   - `SUPABASE_ANON_KEY`: Supabase anon key
   - `API_BASE_URL`: Backend API URL (default: http://localhost:3000)

5. Run the app:
   ```bash
   flutter run
   ```

### Database Setup

1. Create a new Supabase project at [supabase.com](https://supabase.com)

2. Go to the SQL Editor in Supabase

3. Run the contents of `supabase/schema.sql` to create the required tables

## API Endpoints

### POST /api/classify
Classify and save user content using AI.

**Request:**
```json
{
  "content": "Buy groceries tomorrow"
}
```

**Response:**
```json
{
  "success": true,
  "classification": {
    "type": "todo",
    "content": "Buy groceries",
    "tags": ["shopping", "errands"],
    "dueDate": "2024-01-15"
  },
  "result": {
    "type": "todo",
    "data": { ... }
  }
}
```

### GET /api/notes
Fetch all notes.

**Query Parameters:**
- `limit`: Number of notes to return (default: 50)
- `offset`: Pagination offset
- `tag`: Filter by tag

### GET /api/todos
Fetch all todos.

**Query Parameters:**
- `limit`: Number of todos to return (default: 50)
- `offset`: Pagination offset
- `completed`: Filter by completion status (true/false)
- `tag`: Filter by tag

### PATCH /api/todos/:id
Update a todo.

**Request Body:**
```json
{
  "is_completed": true,
  "content": "Updated content",
  "due_date": "2024-01-20",
  "tags": ["new", "tags"]
}
```

### DELETE /api/todos/:id
Delete a todo.

## Environment Variables

### Backend (.env)
| Variable | Description |
|----------|-------------|
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase service role key (for admin operations) |
| `OPENAI_API_KEY` | OpenAI API key |

### Frontend (.env)
| Variable | Description |
|----------|-------------|
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase anon key |
| `API_BASE_URL` | Backend API URL |

## License

MIT
