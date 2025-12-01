\c data_wharehouse_dev;

-- ===================================================================
-- Master schema for "my team" bulletin board
-- - Uses mt_ prefix as requested
-- - Uses timestamptz for timestamps
-- - Enforces FK constraints, uniqueness, and basic checks
-- ===================================================================

-- Optional: pgcrypto for gen_random_bytes() if you plan to generate tokens in SQL
-- CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ========================================
-- Reaction ENUM
-- ========================================
DROP TYPE IF EXISTS mt_reaction_enum;
CREATE TYPE mt_reaction_enum AS ENUM ('thumbs_up','thumbs_down','heart');

-- ========================================
-- Users
-- ========================================
DROP TABLE IF EXISTS mt_users;
CREATE TABLE mt_users (
    id                SERIAL PRIMARY KEY,
    username          TEXT NOT NULL UNIQUE,
    email             TEXT NOT NULL UNIQUE,
    password_hash     TEXT NOT NULL,              -- store bcrypt / argon2 hashes
    first_name        TEXT,
    last_name         TEXT,
    phone             VARCHAR(20),                -- allow international formats
    city              VARCHAR(50),
    state_region      VARCHAR(15),                 -- allow non-US region codes
    zip_code          VARCHAR(12),
    is_active         BOOLEAN DEFAULT TRUE,
    date_created      TIMESTAMPTZ DEFAULT now() NOT NULL,
    last_login        TIMESTAMPTZ
);

-- Index to quickly filter active users (also keeps id for PK scans fast)
CREATE INDEX IF NOT EXISTS idx_mt_users_active
ON mt_users (is_active, id);

-- Simple helpful check (very loose) to catch obvious bad emails
ALTER TABLE mt_users
ADD CONSTRAINT chk_mt_users_email_at CHECK (email LIKE '%@%');

-- ========================================
-- Friends (mutual friendships)
-- - Enforces user_id < friend_id so each friendship stored only once
-- ========================================
DROP TABLE IF EXISTS mt_friends;
CREATE TABLE mt_friends (
    id             SERIAL PRIMARY KEY,
    user_id        INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    friend_id      INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    date_created   TIMESTAMPTZ DEFAULT now() NOT NULL,
    -- store a lightweight state if you later support requests/accepted/pending
    status         VARCHAR(20) DEFAULT 'accepted'           -- accepted | pending | blocked
);

-- Prevent self-friendships
ALTER TABLE mt_friends
ADD CONSTRAINT chk_mt_friends_no_self CHECK (user_id <> friend_id);

-- Enforce single representation for a mutual friendship.
-- We store only the pair with user_id < friend_id to avoid duplicated reversed rows.
ALTER TABLE mt_friends
ADD CONSTRAINT chk_mt_friends_order CHECK (user_id < friend_id);

CREATE UNIQUE INDEX IF NOT EXISTS ux_mt_friends_pair
ON mt_friends (user_id, friend_id);

CREATE INDEX IF NOT EXISTS idx_mt_friends_user
ON mt_friends (user_id);

CREATE INDEX IF NOT EXISTS idx_mt_friends_friend
ON mt_friends (friend_id);

-- ========================================
-- Followers (asymmetric follow relationship)
-- - user_id is the account being followed, follower_id is the follower
-- ========================================
DROP TABLE IF EXISTS mt_followers;
CREATE TABLE mt_followers (
    id             SERIAL PRIMARY KEY,
    user_id        INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    follower_id    INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    date_created   TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- Prevent self-follow
ALTER TABLE mt_followers
ADD CONSTRAINT chk_mt_followers_no_self CHECK (user_id <> follower_id);

-- Each follower can follow a user once
CREATE UNIQUE INDEX IF NOT EXISTS ux_mt_followers_pair
ON mt_followers (user_id, follower_id);

CREATE INDEX IF NOT EXISTS idx_mt_followers_user
ON mt_followers (user_id);

CREATE INDEX IF NOT EXISTS idx_mt_followers_follower
ON mt_followers (follower_id);

-- ========================================
-- Posts
-- - response_to_mssg references same table (threading)
-- ========================================
DROP TABLE IF EXISTS mt_posts;
CREATE TABLE mt_posts (
    id               SERIAL PRIMARY KEY,
    created_by       INT REFERENCES mt_users(id) ON DELETE SET NULL,
    heading          VARCHAR(255),
    content          TEXT,
    response_to_mssg INT REFERENCES mt_posts(id) ON DELETE CASCADE,
    date_created     TIMESTAMPTZ DEFAULT now() NOT NULL,
    edited_at        TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_mt_posts_created_by
ON mt_posts (created_by);

CREATE INDEX IF NOT EXISTS idx_mt_posts_response_to
ON mt_posts (response_to_mssg);

CREATE INDEX IF NOT EXISTS idx_mt_posts_date_created
ON mt_posts (date_created);

-- ========================================
-- Reactions
-- - One reaction per user per post (unique constraint)
-- - Stores the ENUM directly; simplified from two-table approach
-- ========================================
DROP TABLE IF EXISTS mt_post_reactions;
CREATE TABLE mt_post_reactions (
    id            SERIAL PRIMARY KEY,
    post_id       INT NOT NULL REFERENCES mt_posts(id) ON DELETE CASCADE,
    user_id       INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    reaction      mt_reaction_enum NOT NULL,
    date_created  TIMESTAMPTZ DEFAULT now() NOT NULL
);

-- Each user can have at most one reaction per post
CREATE UNIQUE INDEX IF NOT EXISTS ux_reaction_post_user
ON mt_post_reactions (post_id, user_id);

CREATE INDEX IF NOT EXISTS idx_reaction_post
ON mt_post_reactions (post_id);

CREATE INDEX IF NOT EXISTS idx_reaction_user
ON mt_post_reactions (user_id);

-- ========================================
-- Post Read Status
-- - Tracks which users have read a given post
-- ========================================
DROP TABLE IF EXISTS mt_post_status;
CREATE TABLE mt_post_status (
    id           SERIAL PRIMARY KEY,
    post_id      INT NOT NULL REFERENCES mt_posts(id) ON DELETE CASCADE,
    read_by      INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    date_read    TIMESTAMPTZ DEFAULT now() NOT NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_post_status_post_user
ON mt_post_status (post_id, read_by);

CREATE INDEX IF NOT EXISTS idx_post_status_post
ON mt_post_status (post_id);

CREATE INDEX IF NOT EXISTS idx_post_status_user
ON mt_post_status (read_by);

-- ========================================
-- User Sessions
-- - Stores server-side sessions/tokens
-- ========================================
DROP TABLE IF EXISTS mt_user_sessions;
CREATE TABLE mt_user_sessions (
    id            SERIAL PRIMARY KEY,
    user_id       INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    session_token VARCHAR(255) NOT NULL UNIQUE,
    ip_address    VARCHAR(45),
    user_agent    TEXT,
    created_at    TIMESTAMPTZ DEFAULT now() NOT NULL,
    expires_at    TIMESTAMPTZ NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_user_sessions_user
ON mt_user_sessions (user_id);

CREATE INDEX IF NOT EXISTS idx_user_sessions_expires
ON mt_user_sessions (expires_at);

-- ========================================
-- Useful helper: materialized counts or summary tables can be added later
-- ========================================

-- ========================================
-- The following allows for automated session cleanups
-- Session Cleanup Option: A
-- Enaable cron
-- ========================================
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- ========================================
-- Create a clean up function
-- ========================================
CREATE OR REPLACE FUNCTION clean_expired_sessions()
RETURNS void AS $$
BEGIN
    DELETE FROM mt_user_sessions
    WHERE expires_at < now();
END;
$$ LANGUAGE plpgsql;


-- ========================================
-- Schedule a cleanup every hour
-- ========================================
SELECT cron.schedule(
    'mt_session_cleanup_hourly',
    '0 * * * *',   -- every hour at minute 0
    $$SELECT clean_expired_sessions();$$
);


-- ========================================
-- Session Cleanup Option: B 
-- Add trigger
-- ========================================

CREATE OR REPLACE FUNCTION clean_sessions_on_insert()
RETURNS TRIGGER AS $$
BEGIN
    DELETE FROM mt_user_sessions
    WHERE expires_at < now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- ========================================
-- Attach trigger to Insert into sessions
-- ========================================
CREATE TRIGGER trg_clean_sessions
AFTER INSERT ON mt_user_sessions
FOR EACH STATEMENT
EXECUTE FUNCTION clean_sessions_on_insert();



-- ========================================
-- End of schema
-- ========================================


-- psql -U postgres -f db/schema.sql
