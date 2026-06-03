CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN   DEFAULT TRUE
);
CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);
-- 1. Tối ưu hóa truy vấn tìm kiếm bài đăng công khai theo từ khóa:
SELECT * FROM post
WHERE is_public = TRUE AND content ILIKE '%du lịch%';

-- a. Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_post_content_lower_trgm
    ON post USING GIN ((LOWER(content)) gin_trgm_ops);

SELECT * FROM post
WHERE is_public = TRUE AND LOWER(content) LIKE '%du lịch%';

-- b. So sánh hiệu suất trước và sau khi tạo chỉ mục
EXPLAIN ANALYZE
SELECT * FROM post
WHERE is_public = TRUE AND LOWER(content) LIKE '%du lịch%';

-- 2. Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):
SELECT * FROM post WHERE tags @> ARRAY['travel'];
-- a. Tạo GIN Index cho cột tags
CREATE INDEX idx_post_tags_gin
    ON post USING GIN (tags);
-- b. Phân tích hiệu suất bằng EXPLAIN ANALYZE
EXPLAIN ANALYZE
SELECT * FROM post WHERE tags @> ARRAY['travel'];
