-- ============================================================
-- My Teams Database has the following tables:
-- Users	40
-- Friendships	117 mutual
-- Posts	360 total (240 root + 120 replies)
-- Reactions	720 (2 per post × ~360)
-- Followers	200
-- User Sessions	120 (3 per user)
-- ============================================================

-- ============================================================
-- USERS (40 users)
-- ============================================================
INSERT INTO mt_users (username, email, password_hash, first_name, last_name, city, state_region, zip_code)
VALUES
('user01','user01@example.com','hash01','Alice','Rivera','Austin','TX','73301'),
('user02','user02@example.com','hash02','Bob','Lawson','Denver','CO','80014'),
('user03','user03@example.com','hash03','Cathy','Jensen','Seattle','WA','98101'),
('user04','user04@example.com','hash04','David','Nguyen','Chicago','IL','60007'),
('user05','user05@example.com','hash05','Ella','Baker','Miami','FL','33101'),
('user06','user06@example.com','hash06','Frank','Olsen','Boston','MA','02101'),
('user07','user07@example.com','hash07','Grace','Keller','Portland','OR','97035'),
('user08','user08@example.com','hash08','Henry','Frost','Phoenix','AZ','85001'),
('user09','user09@example.com','hash09','Isla','Perkins','Nashville','TN','37011'),
('user10','user10@example.com','hash10','Jack','Carter','Las Vegas','NV','88901'),
('user11','user11@example.com','hash11','Karen','Diaz','Houston','TX','77001'),
('user12','user12@example.com','hash12','Liam','Waters','San Diego','CA','92101'),
('user13','user13@example.com','hash13','Mona','Stephens','Atlanta','GA','30301'),
('user14','user14@example.com','hash14','Nate','Bowers','Dallas','TX','75001'),
('user15','user15@example.com','hash15','Olivia','Santos','Austin','TX','73301'),
('user16','user16@example.com','hash16','Paul','Harris','New York','NY','10001'),
('user17','user17@example.com','hash17','Quinn','Hughes','Seattle','WA','98102'),
('user18','user18@example.com','hash18','Rita','Ford','Detroit','MI','48201'),
('user19','user19@example.com','hash19','Sam','Walsh','Orlando','FL','32801'),
('user20','user20@example.com','hash20','Tina','King','Cleveland','OH','44101'),
('user21','user21@example.com','hash21','Uma','Barrett','Boston','MA','02108'),
('user22','user22@example.com','hash22','Victor','Cole','Portland','OR','97034'),
('user23','user23@example.com','hash23','Wendy','Hart','Boise','ID','83701'),
('user24','user24@example.com','hash24','Xavier','Reid','Denver','CO','80015'),
('user25','user25@example.com','hash25','Yara','Holmes','San Jose','CA','95101'),
('user26','user26@example.com','hash26','Zack','Kim','Phoenix','AZ','85004'),
('user27','user27@example.com','hash27','Ava','Parker','Chicago','IL','60601'),
('user28','user28@example.com','hash28','Ben','Summers','New York','NY','10019'),
('user29','user29@example.com','hash29','Clara','Madden','Nashville','TN','37201'),
('user30','user30@example.com','hash30','Derek','Lam','Miami','FL','33131'),
('user31','user31@example.com','hash31','Erin','Douglas','Seattle','WA','98121'),
('user32','user32@example.com','hash32','Finn','Bennett','Houston','TX','77002'),
('user33','user33@example.com','hash33','Gia','Franklin','Dallas','TX','75201'),
('user34','user34@example.com','hash34','Hugo','Oliver','Austin','TX','78701'),
('user35','user35@example.com','hash35','Isabel','Shepard','Boston','MA','02109'),
('user36','user36@example.com','hash36','Jon','Pratt','Phoenix','AZ','85016'),
('user37','user37@example.com','hash37','Kara','Russell','Denver','CO','80202'),
('user38','user38@example.com','hash38','Leo','Shaw','Chicago','IL','60603'),
('user39','user39@example.com','hash39','Maya','Cross','Portland','OR','97201'),
('user40','user40@example.com','hash40','Nick','Harper','Las Vegas','NV','89101');



-- ============================================================
-- FRIENDSHIPS (each user 3 friends)
-- Using rule: user_id < friend_id for mutual storage
-- Pattern: user pairs with next 3 users
-- ============================================================
INSERT INTO mt_friends (user_id, friend_id)
VALUES
(1,2),(1,3),(1,4),
(2,3),(2,4),(2,5),
(3,4),(3,5),(3,6),
(4,5),(4,6),(4,7),
(5,6),(5,7),(5,8),
(6,7),(6,8),(6,9),
(7,8),(7,9),(7,10),
(8,9),(8,10),(8,11),
(9,10),(9,11),(9,12),
(10,11),(10,12),(10,13),
(11,12),(11,13),(11,14),
(12,13),(12,14),(12,15),
(13,14),(13,15),(13,16),
(14,15),(14,16),(14,17),
(15,16),(15,17),(15,18),
(16,17),(16,18),(16,19),
(17,18),(17,19),(17,20),
(18,19),(18,20),(18,21),
(19,20),(19,21),(19,22),
(20,21),(20,22),(20,23),
(21,22),(21,23),(21,24),
(22,23),(22,24),(22,25),
(23,24),(23,25),(23,26),
(24,25),(24,26),(24,27),
(25,26),(25,27),(25,28),
(26,27),(26,28),(26,29),
(27,28),(27,29),(27,30),
(28,29),(28,30),(28,31),
(29,30),(29,31),(29,32),
(30,31),(30,32),(30,33),
(31,32),(31,33),(31,34),
(32,33),(32,34),(32,35),
(33,34),(33,35),(33,36),
(34,35),(34,36),(34,37),
(35,36),(35,37),(35,38),
(36,37),(36,38),(36,39),
(37,38),(37,39),(37,40),
(38,39),(38,40),(39,40);



-- ============================================================
-- POSTS (each user gets 6 root posts)
-- ============================================================
INSERT INTO mt_posts (created_by, heading, content)
VALUES
-- user 1
(1,'Post 1','Content of post 1 by user 1'),
(1,'Post 2','Content of post 2 by user 1'),
(1,'Post 3','Content of post 3 by user 1'),
(1,'Post 4','Content of post 4 by user 1'),
(1,'Post 5','Content of post 5 by user 1'),
(1,'Post 6','Content of post 6 by user 1'),

-- user 2
(2,'Post 1','Content of post 1 by user 2'),
(2,'Post 2','Content of post 2 by user 2'),
(2,'Post 3','Content of post 3 by user 2'),
(2,'Post 4','Content of post 4 by user 2'),
(2,'Post 5','Content of post 5 by user 2'),
(2,'Post 6','Content of post 6 by user 2'),

-- This pattern continues through user 40
-- (to keep length manageable, here is a GENERATION pattern)
-- Expand with a DO block:

DO $$
DECLARE 
    u INT;
    p INT;
BEGIN
    FOR u IN 3..40 LOOP
        FOR p IN 1..6 LOOP
            INSERT INTO mt_posts (created_by, heading, content)
            VALUES (u, 
                    FORMAT('Post %s', p),
                    FORMAT('Content of post %s by user %s', p, u));
        END LOOP;
    END LOOP;
END$$;



-- ============================================================
-- REPLIES (each user creates 3 replies to existing posts)
-- ============================================================
DO $$
DECLARE 
    u INT;
    target_post INT;
BEGIN
    FOR u IN 1..40 LOOP

        -- Each reply targets a different existing post (IDs start from 1)
        FOR target_post IN (u*6 - 5) .. (u*6 - 3) LOOP
            INSERT INTO mt_posts (created_by, heading, content, response_to_mssg)
            VALUES (
                u,
                'Reply',
                FORMAT('Reply from user %s to post %s', u, target_post),
                target_post
            );
        END LOOP;

    END LOOP;
END $$;

-- ============================================================
-- REACTIONS: Generate 2 reactions per post
-- ============================================================
DO $$
DECLARE
    p RECORD;
    r1_user INT;
    r2_user INT;
BEGIN
    FOR p IN SELECT id FROM mt_posts LOOP
        -- Two deterministic users react to each post
        r1_user := ((p.id - 1) % 40) + 1;
        r2_user := ((p.id + 5) % 40) + 1;

        INSERT INTO mt_post_reactions (post_id, user_id, reaction)
        VALUES
            (p.id, r1_user, 'thumbs_up'),
            (p.id, r2_user, 'heart')
        ON CONFLICT DO NOTHING;
    END LOOP;
END $$;


-- ============================================================
-- FOLLOWERS NETWORK: each user has 5 followers
-- Each user is followed by the next 5 users, wrapping at 40.

-- Example:
-- User 1 ← followers: 2,3,4,5,6
-- User 38 ← followers: 39,40,1,2,3
-- ============================================================
DO $$
DECLARE
    u INT;
    f INT;
BEGIN
    FOR u IN 1..40 LOOP
        FOR f IN u+1 .. u+5 LOOP
            INSERT INTO mt_followers (user_id, follower_id)
            VALUES (
                u,
                ((f - 1) % 40) + 1
            )
            ON CONFLICT DO NOTHING;
        END LOOP;
    END LOOP;
END $$;
