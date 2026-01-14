use test;
CREATE TABLE post_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    old_content TEXT,
    new_content TEXT,
    changed_at DATETIME,
    changed_by_user_id INT,
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON DELETE CASCADE
);

DELIMITER $$

CREATE TRIGGER trg_posts_before_update
BEFORE UPDATE ON posts
FOR EACH ROW
BEGIN
    IF OLD.content <> NEW.content THEN
        INSERT INTO post_history (
            post_id,
            old_content,
            new_content,
            changed_at,
            changed_by_user_id
        )
        VALUES (
            OLD.post_id,
            OLD.content,
            NEW.content,
            NOW(),
            OLD.user_id
        );
    END IF;
END$$

DELIMITER ;

UPDATE posts
SET content = 'Hello world from Alice (edited)'
WHERE post_id = 1;
UPDATE posts
SET content = 'Charlie sharing thoughts (updated version)'
WHERE post_id = 4;
SELECT * FROM post_history;

-- kiểm tra trước và sau update post
SELECT post_id, like_count FROM posts WHERE post_id = 1;
