CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS couples (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL DEFAULT 'just us', invite_code text NOT NULL UNIQUE, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS users (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, display_name text NOT NULL, email text NOT NULL UNIQUE, password_hash text NOT NULL, timezone text NOT NULL CHECK (timezone IN ('Asia/Dubai','Asia/Kolkata')), created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS moments (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), body text, audio_data bytea, audio_blob_path text, audio_mime text, created_at timestamptz NOT NULL DEFAULT now(), CHECK (body IS NOT NULL OR audio_data IS NOT NULL OR audio_blob_path IS NOT NULL));
CREATE TABLE IF NOT EXISTS songs (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), title text NOT NULL, artist text, url text NOT NULL, note text, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS moods (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), mood text NOT NULL, note text, day date NOT NULL DEFAULT CURRENT_DATE, created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(user_id,day));
CREATE TABLE IF NOT EXISTS hugs (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, sender_id uuid NOT NULL REFERENCES users(id), created_at timestamptz NOT NULL DEFAULT now(), received_at timestamptz);
CREATE TABLE IF NOT EXISTS notifications (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, sender_id uuid NOT NULL REFERENCES users(id), kind text NOT NULL CHECK(kind IN ('thinking_of_you','hug')), message text, seen_at timestamptz, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS memories (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), title text NOT NULL, body text, media_url text, memory_date date NOT NULL DEFAULT CURRENT_DATE, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS bucket_list (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), title text NOT NULL, details text, place text, completed_at timestamptz, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE IF NOT EXISTS home_ideas (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), couple_id uuid NOT NULL REFERENCES couples(id) ON DELETE CASCADE, user_id uuid NOT NULL REFERENCES users(id), title text NOT NULL, category text NOT NULL DEFAULT 'Inspiration', note text, image_url text, source_url text, created_at timestamptz NOT NULL DEFAULT now());
CREATE INDEX IF NOT EXISTS moments_couple_created_idx ON moments(couple_id,created_at DESC);
CREATE INDEX IF NOT EXISTS memories_couple_date_idx ON memories(couple_id,memory_date DESC);
CREATE INDEX IF NOT EXISTS notifications_couple_created_idx ON notifications(couple_id,created_at DESC);

-- Safe migration when this schema is applied over the earlier database version.
ALTER TABLE moments ADD COLUMN IF NOT EXISTS audio_blob_path text;
ALTER TABLE moments DROP CONSTRAINT IF EXISTS moments_check;
ALTER TABLE moments DROP CONSTRAINT IF EXISTS moments_content_check;
ALTER TABLE moments ADD CONSTRAINT moments_content_check CHECK (body IS NOT NULL OR audio_data IS NOT NULL OR audio_blob_path IS NOT NULL);
