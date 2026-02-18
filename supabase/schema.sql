-- AI Notes App Database Schema
-- Supabase SQL file

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Notes table
CREATE TABLE notes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    tags JSONB DEFAULT '[]'::jsonb
);

-- Todos table
CREATE TABLE todos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content TEXT NOT NULL,
    due_date DATE,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    tags JSONB DEFAULT '[]'::jsonb
);

-- Create indexes for better query performance
CREATE INDEX idx_notes_created_at ON notes(created_at DESC);
CREATE INDEX idx_todos_created_at ON todos(created_at DESC);
CREATE INDEX idx_todos_is_completed ON todos(is_completed);

-- Enable Row Level Security (RLS)
ALTER TABLE notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE todos ENABLE ROW LEVEL SECURITY;

-- Create policies (adjust as needed for your app)
CREATE POLICY "Enable all access for authenticated users" ON notes
    FOR ALL
    TO authenticated
    USING (true);

CREATE POLICY "Enable all access for authenticated users" ON todos
    FOR ALL
    TO authenticated
    USING (true);

-- Create a function to handle AI classification tags
CREATE OR REPLACE FUNCTION update_tags_from_ai()
RETURNS TRIGGER AS $$
BEGIN
    NEW.tags = COALESCE(NEW.tags, '[]'::jsonb);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers to set tags
CREATE TRIGGER set_notes_tags_default
    BEFORE INSERT ON notes
    FOR EACH ROW
    EXECUTE FUNCTION update_tags_from_ai();

CREATE TRIGGER set_todos_tags_default
    BEFORE INSERT ON todos
    FOR EACH ROW
    EXECUTE FUNCTION update_tags_from_ai();
