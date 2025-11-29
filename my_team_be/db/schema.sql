\c data_wharehouse_dev;


-- ========================================
-- my_team Users Table
-- ========================================
DROP TABLE IF EXISTS mt_users;
CREATE TABLE mt_users (
    id SERIAL PRIMARY KEY,
    username TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL, -- Store hashed passwords (e.g., bcrypt)
    first_name TEXT,
    last_name TEXT,
    phone VARCHAR(10),
    city VARCHAR(50),
    state_region VARCHAR(2),
    zip_code VARCHAR(9),
    is_active BOOLEAN DEFAULT TRUE, -- To enable/disable user accounts
    date_created TIMESTAMP DEFAULT now(),
    last_login TIMESTAMP
);

CREATE INDEX active_user_status
ON mt_users(id, is_active);

-- =======================================
--  friends table
-- =======================================
DROP TABLE IF EXISTS mt_friends;
CREATE TABLE mt_friends (
  id SERIAL PRIMARY KEY,
  user_id INT,
  friend_id INT,
  date_created TIMESTAMP
);

CREATE INDEX mt_friends_idx
ON mt_friends(friend_id);

-- =======================================
- follow friends
-- =======================================
DROP TABLE IF EXISTS mt_followers;
CREATE TABLE mt_followers (
  id SERIAL PRIMARY KEY,
  user_id INT,
  follower_id INT,
  date_created TIMESTAMP
);

CREATE INDEX mt_followers_idx
ON mt_followers(follower_id);

-- ========================================
-- Posts Table
-- ========================================mm
DROP TABLE IF EXISTS mt_posts_001;
CREATE TABLE mt_posts_001 (
    id SERIAL PRIMARY KEY,
    created_by INT REFERENCES mt_users(id) ON DELETE SET NULL,
    heading VARCHAR(255),
    content TEXT,
    response_to_mssg INT REFERENCES mt_posts_001(id) ON DELETE CASCADE,
    date_created TIMESTAMP DEFAULT now()
);

CREATE INDEX response_to_mssg_idx
ON mt_posts_001(response_to_mssg);

CREATE INDEX mt_post_create_date
ON mt_posts_001(date_created);

-- ========================================
-- Reaction ENUM Type
-- ========================================
DROP TYPE IF EXISTS reaction_enum;
CREATE TYPE reaction_enum AS ENUM ('thumbs_up','thumbs_down','heart');

-- ========================================
-- Reaction Table
-- ========================================
DROP TABLE IF EXISTS mt_reaction;
CREATE TABLE mt_reaction (
    id SERIAL PRIMARY KEY,
    post_id INT NOT NULL REFERENCES mt_posts_001(id) ON DELETE CASCADE,
    flag_id INT,
    UNIQUE(post_id, flag_id)
);

-- ========================================
-- Flags Table
-- ========================================
DROP TABLE IF EXISTS mt_flags;
CREATE TABLE mt_flags (
    id SERIAL PRIMARY KEY,
    reaction_id INT NOT NULL REFERENCES mt_reaction(id) ON DELETE CASCADE,
    flag_item reaction_enum NOT NULL
);

-- ========================================
-- Post Status Table
-- ========================================
DROP TABLE IF EXISTS mt_post_status;
CREATE TABLE mt_post_status (
    id SERIAL PRIMARY KEY,
    post_id INT NOT NULL REFERENCES mt_posts_001(id) ON DELETE CASCADE,
    read_by INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    date_read TIMESTAMP DEFAULT now(),
    UNIQUE(post_id, read_by)
);

-- ========================================
-- User Sessions Table (for login/auth)
-- ========================================
DROP TABLE IF EXISTS mt_user_sessions;
CREATE TABLE mt_user_sessions (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES mt_users(id) ON DELETE CASCADE,
    session_token VARCHAR(255) UNIQUE NOT NULL,
    ip_address VARCHAR(45), -- optional: track user's IP
    user_agent TEXT,        -- optional: track browser/device
    created_at TIMESTAMP DEFAULT now(),
    expires_at TIMESTAMP NOT NULL
);

CREATE INDEX idx_user_session
ON mt_user_sessions(user_id);



-- psql -U postgres -f db/schema.sql
