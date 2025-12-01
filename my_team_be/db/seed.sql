-- ========================================
-- Sample Users
-- ========================================

INSERT INTO mt_users (username, email, password_hash, first_name, last_name)
VALUES
('user1', 'user1@example.com', 'hash1', 'First1', 'Last1'),
('user2', 'user2@example.com', 'hash2', 'First2', 'Last2'),
('user3', 'user3@example.com', 'hash3', 'First3', 'Last3'),
('user4', 'user4@example.com', 'hash4', 'First4', 'Last4'),
('user5', 'user5@example.com', 'hash5', 'First5', 'Last5'),
('user6', 'user6@example.com', 'hash6', 'First6', 'Last6'),
('user7', 'user7@example.com', 'hash7', 'First7', 'Last7'),
('user8', 'user8@example.com', 'hash8', 'First8', 'Last8'),
('user9', 'user9@example.com', 'hash9', 'First9', 'Last9'),
('user10', 'user10@example.com', 'hash10', 'First10', 'Last10'),
('user11', 'user11@example.com', 'hash11', 'First11', 'Last11'),
('user12', 'user12@example.com', 'hash12', 'First12', 'Last12'),
('user13', 'user13@example.com', 'hash13', 'First13', 'Last13'),
('user14', 'user14@example.com', 'hash14', 'First14', 'Last14'),
('user15', 'user15@example.com', 'hash15', 'First15', 'Last15'),
('user16', 'user16@example.com', 'hash16', 'First16', 'Last16'),
('user17', 'user17@example.com', 'hash17', 'First17', 'Last17'),
('user18', 'user18@example.com', 'hash18', 'First18', 'Last18'),
('user19', 'user19@example.com', 'hash19', 'First19', 'Last19'),
('user20', 'user20@example.com', 'hash20', 'First20', 'Last20'),
('user21', 'user21@example.com', 'hash21', 'First21', 'Last21'),
('user22', 'user22@example.com', 'hash22', 'First22', 'Last22'),
('user23', 'user23@example.com', 'hash23', 'First23', 'Last23'),
('user24', 'user24@example.com', 'hash24', 'First24', 'Last24'),
('user25', 'user25@example.com', 'hash25', 'First25', 'Last25'),
('user26', 'user26@example.com', 'hash26', 'First26', 'Last26'),
('user27', 'user27@example.com', 'hash27', 'First27', 'Last27'),
('user28', 'user28@example.com', 'hash28', 'First28', 'Last28'),
('user29', 'user29@example.com', 'hash29', 'First29', 'Last29'),
('user30', 'user30@example.com', 'hash30', 'First30', 'Last30');

-- ========================================
-- Sample Posts
-- Each user has 5 posts
-- ========================================

-- ========================================
-- Sample Posts for mt_posts
-- ========================================

DO $$
DECLARE
    u INT;          -- user loop
    p INT;          -- post loop
    r1 INT;         -- first response post_id
    r2 INT;         -- second response post_id
    max_post_id INT;
BEGIN
    -- Step 1: Create 5 posts per user
    FOR u IN 1..30 LOOP
        FOR p IN 1..5 LOOP
            INSERT INTO mt_posts (created_by, heading, content)
            VALUES (
                u,
                'Post ' || p || ' by User ' || u,
                'This is the content of post ' || p || ' by user ' || u
            );
        END LOOP;
    END LOOP;

    -- Step 2: Each user creates 2 responses to random posts (not own posts)
    SELECT MAX(id) INTO max_post_id FROM mt_posts;

    FOR u IN 1..30 LOOP
        -- Pick first random post to respond to
        LOOP
            r1 := (FLOOR(RANDOM() * max_post_id) + 1)::INT;
            EXIT WHEN (SELECT created_by FROM mt_posts WHERE id = r1) != u;
        END LOOP;
        INSERT INTO mt_posts (created_by, heading, content, response_to_mssg)
        VALUES (
            u,
            'Response 1 by User ' || u,
            'This is a response by user ' || u,
            r1
        );

        -- Pick second random post to respond to (different post)
        LOOP
            r2 := (FLOOR(RANDOM() * max_post_id) + 1)::INT;
            EXIT WHEN (SELECT created_by FROM mt_posts WHERE id = r2) != u AND r2 != r1;
        END LOOP;
        INSERT INTO mt_posts (created_by, heading, content, response_to_mssg)
        VALUES (
            u,
            'Response 2 by User ' || u,
            'This is another response by user ' || u,
            r2
        );
    END LOOP;
END $$;


-- ========================================
-- Sample Responses
-- Each user has 2 responses to random posts
-- ========================================

DO $$
DECLARE
    u INT;
    r1 INT;
    r2 INT;
    max_post_id INT;
BEGIN
    SELECT MAX(id) INTO max_post_id FROM mt_posts_001;

    FOR u IN 1..30 LOOP
        -- pick 2 random posts to respond to (not own posts)
        LOOP
            r1 := (FLOOR(RANDOM() * max_post_id) + 1)::INT;
            EXIT WHEN (SELECT created_by FROM mt_posts_001 WHERE id = r1) != u;
        END LOOP;
        INSERT INTO mt_posts_001 (created_by, heading, content, response_to_mssg)
        VALUES (u, 'Response 1 by User ' || u, 'This is a response by user ' || u, r1);

        LOOP
            r2 := (FLOOR(RANDOM() * max_post_id) + 1)::INT;
            EXIT WHEN (SELECT created_by FROM mt_posts_001 WHERE id = r2) != u AND r2 != r1;
        END LOOP;
        INSERT INTO mt_posts_001 (created_by, heading, content, response_to_mssg)
        VALUES (u, 'Response 2 by User ' || u, 'This is another response by user ' || u, r2);
    END LOOP;
END $$;


-- ========================================
-- Sample Reactions
-- ========================================

DO $$
DECLARE
    post RECORD;
    flag_types reaction_enum[] := ARRAY['thumbs_up','thumbs_down','heart'];
    flag reaction_enum;
    random_flag_idx INT;
BEGIN
    -- Loop through all posts
    FOR post IN SELECT id FROM mt_posts_001 LOOP
        -- For each post, generate 1 to 3 random reactions
        FOR i IN 1..FLOOR(RANDOM() * 3 + 1) LOOP
            -- Pick a random flag
            random_flag_idx := FLOOR(RANDOM() * 3 + 1);
            flag := flag_types[random_flag_idx];

            -- Insert into mt_reaction
            INSERT INTO mt_reaction (post_id, flag_id)
            VALUES (post.id, i) -- Using i as a placeholder flag_id
            ON CONFLICT (post_id, flag_id) DO NOTHING;

            -- Insert into mt_flags with the random reaction type
            INSERT INTO mt_flags (reaction_id, flag_item)
            VALUES (
                currval('mt_reaction_id_seq'), -- link to last reaction inserted
                flag
            );
        END LOOP;
    END LOOP;
END $$;

-- ========================================
-- Sample Post Status (Read By Users)
-- ========================================

DO $$
DECLARE
    post RECORD;
    user_id INT;
    num_reads INT;
    selected_users INT[];
    u INT;
BEGIN
    -- Loop through all posts
    FOR post IN SELECT id FROM mt_posts_001 LOOP
        -- Randomly decide how many users have read this post (1 to 5)
        num_reads := FLOOR(RANDOM() * 5 + 1)::INT;
        selected_users := ARRAY[]::INT[];

        -- Select unique random users for this post
        WHILE array_length(selected_users,1) IS NULL OR array_length(selected_users,1) < num_reads LOOP
            u := FLOOR(RANDOM() * 30 + 1)::INT; -- user IDs 1..30
            IF NOT u = ANY(selected_users) THEN
                selected_users := selected_users || u;
            END IF;
        END LOOP;

        -- Insert read status for selected users
        FOREACH user_id IN ARRAY selected_users LOOP
            INSERT INTO mt_post_status (post_id, read_by)
            VALUES (post.id, user_id)
            ON CONFLICT (post_id, read_by) DO NOTHING;
        END LOOP;
    END LOOP;
END $$;


-- ========================================
-- Sample User Sessions
-- ========================================

DO $$
DECLARE
    u INT;
    num_sessions INT;
    s INT;
    token TEXT;
BEGIN
    FOR u IN 1..30 LOOP
        -- Random number of sessions per user (1–3)
        num_sessions := FLOOR(RANDOM() * 3 + 1)::INT;

        FOR s IN 1..num_sessions LOOP
            -- Generate a random session token (simple example)
            token := encode(gen_random_bytes(16), 'hex');

            -- Insert session with random expiration (1 to 7 days from now)
            INSERT INTO mt_user_sessions (user_id, session_token, expires_at, ip_address, user_agent)
            VALUES (
                u,
                token,
                now() + (FLOOR(RANDOM() * 7 + 1) || ' days')::interval,
                '192.168.' || FLOOR(RANDOM() * 255) || '.' || FLOOR(RANDOM() * 255),
                'Mozilla/5.0 (TestAgent ' || s || ')'
            );
        END LOOP;
    END LOOP;
END $$;
