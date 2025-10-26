-- Script khởi tạo dữ liệu ban đầu cho MySQL
-- File này sẽ được execute tự động khi MySQL container khởi động

CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20)
);

-- Thêm dữ liệu mẫu
INSERT INTO users (name, email, phone) VALUES
('Nguyen Van A', 'nguyenvana@example.com', '0123456789'),
('Tran Thi B', 'tranthib@example.com', '0987654321'),
('Le Van C', 'levanc@example.com', '0912345678');

