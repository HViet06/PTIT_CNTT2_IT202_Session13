use test;

INSERT INTO posts (user_id, content, created_at)
VALUES (2, 'Another post by Bob', NOW());


DELIMITER $$

CREATE TRIGGER trg_like_before_insert
BEFORE INSERT ON likes
FOR EACH ROW
BEGIN
    DECLARE post_owner INT;

    -- Lấy user_id của chủ bài đăng
    SELECT user_id INTO post_owner
    FROM posts
    WHERE post_id = NEW.post_id;

    -- Nếu user tự like bài của mình thif báo lỗi
    IF NEW.user_id = post_owner THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User cannot like their own post';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_like_after_insert
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
    UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END$$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER trg_like_after_delete
AFTER DELETE ON likes
FOR EACH ROW
BEGIN
    UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_like_after_update
AFTER UPDATE ON likes
FOR EACH ROW
BEGIN
    IF OLD.post_id <> NEW.post_id THEN
        -- Giảm like của post cũ
        UPDATE posts
        SET like_count = like_count - 1
        WHERE post_id = OLD.post_id;

        -- Tăng like của post mới
        UPDATE posts
        SET like_count = like_count + 1
        WHERE post_id = NEW.post_id;
    END IF;
END$$

DELIMITER ;

-- test
-- INSERT INTO likes (user_id, post_id) VALUES (1, 1);

INSERT INTO likes (user_id, post_id) VALUES (2, 1);
SELECT post_id, like_count FROM posts WHERE post_id = 1;

-- Chuyển lượt like của Bob từ post 1 sang post 2
UPDATE likes
SET post_id = 2
WHERE user_id = 2 AND post_id = 1;
SELECT post_id, like_count FROM posts WHERE post_id IN (1, 2);

SELECT post_id, like_count FROM posts WHERE post_id IN (1, 2);
SELECT post_id, like_count FROM posts WHERE post_id = 2;
SELECT * FROM posts;
SELECT * FROM user_statistics;

