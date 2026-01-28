CREATE DATABASE IF NOT EXISTS SocialNetworkDBV2;

USE SocialNetworkDBV2;

-- 1. Tạo bảng Users (Người dùng)
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    total_posts INT DEFAULT 0
);
 
-- 2. Tạo bảng Posts (Bài viết)
CREATE TABLE IF NOT EXISTS posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- 3. Tạo dữ liệu mẫu
INSERT INTO users (username) VALUES ('nguyen_van_a');
INSERT INTO users (username) VALUES ('le_thi_b');

SELECT * FROM users;

-- 3. Yêu cầu bài toán
-- Trong hệ thống này, số lượng bài viết của user được lưu trữ cứng trong cột users.total_posts 
-- để tăng tốc độ truy vấn. Khi user đăng bài mới, hệ thống phải làm 2 việc cùng lúc:

-- Lưu bài viết vào bảng posts.
-- Tăng total_posts của user đó lên 1 đơn vị.
-- Task 1: Viết Stored Procedure sp_create_post
-- Viết một Stored Procedure có tên sp_create_post nhận vào 2 tham số:

-- p_user_id (INT)
-- p_content (TEXT)
-- Yêu cầu logic:

-- Validation: Kiểm tra nếu p_content bị rỗng hoặc NULL thì báo lỗi và 
-- dừng thực hiện (Không mở Transaction).
-- Transaction: Thực hiện 2 thao tác ghi dữ liệu (Insert bài viết và Update số lượng) 
-- trong một giao dịch. Đảm bảo cả hai cùng thành công hoặc cùng thất bại.
DELIMITER //
CREATE PROCEDURE sp_create_post (IN p_user_id INT, IN p_content TEXT)
BEGIN
    DECLARE exit HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Đã xảy ra lỗi khi đăng bài! Giao dịch đã được rollback.';
    END;
    IF p_content IS NULL OR LENGTH(TRIM(p_content)) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Nội dung bài viết không được để trống!';
    END IF;
    START TRANSACTION;
		INSERT INTO posts (user_id, content)
		VALUES (p_user_id, p_content);

		UPDATE users
		SET total_posts = total_posts + 1
		WHERE user_id = p_user_id;

		IF ROW_COUNT() = 0 THEN
			SIGNAL SQLSTATE '45000'
				SET MESSAGE_TEXT = 'User không tồn tại! Giao dịch đã được rollback.';
		END IF;
    COMMIT;
END//
DELIMITER ;

SELECt * FROM users;
SELECT * FROM posts;

CALL sp_create_post(1, '500 bài code thiếu nhi');