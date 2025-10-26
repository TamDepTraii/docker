# Hướng Dẫn Chạy SpringBoot với MySQL trong Docker

## 📋 Yêu Cầu
- Docker và Docker Compose đã cài đặt
- Git (tùy chọn)

## 🚀 Các Bước Thực Hiện

### 1. Build Docker Image cho SpringBoot Application
```cmd
docker build -t springboot-mysql-app:1.0 .
```

### 2. Chạy Docker Compose (khuyến nghị - tự động khởi động cả SpringBoot và MySQL)
```cmd
docker-compose up -d
```

Lệnh này sẽ:
- Khởi động MySQL container với dữ liệu được mount vào thư mục `./mysql-data`
- Khởi động SpringBoot container
- Tạo network để hai container giao tiếp với nhau
- Chạy initialization script từ `./mysql-init/init.sql`

### 3. Kiểm Tra Containers
```cmd
docker-compose ps
```

### 4. Xem Logs
```cmd
docker-compose logs -f springboot
docker-compose logs -f mysql
```

## 📡 API Endpoints

### Home
- GET `http://localhost:8080/` - Kiểm tra ứng dụng đang chạy

### Health Check
- GET `http://localhost:8080/health` - Kiểm tra tình trạng ứng dụng

### User Management
- GET `http://localhost:8080/api/users` - Lấy danh sách tất cả user
- GET `http://localhost:8080/api/users/{id}` - Lấy user theo ID
- POST `http://localhost:8080/api/users` - Tạo user mới
  ```json
  {
    "name": "John Doe",
    "email": "john@example.com",
    "phone": "0123456789"
  }
  ```
- PUT `http://localhost:8080/api/users/{id}` - Cập nhật user
- DELETE `http://localhost:8080/api/users/{id}` - Xóa user

## 📁 Data Mounting

### Bind Mount (MySQL Data)
- **Vị trí trên Host**: `./mysql-data`
- **Vị trí trong Container**: `/var/lib/mysql`
- Dữ liệu MySQL được lưu trực tiếp trên máy chủ
- Dữ liệu sẽ được giữ lại ngay cả khi container bị xóa

### Bind Mount (MySQL Init Scripts)
- **Vị trí trên Host**: `./mysql-init`
- **Vị trí trong Container**: `/docker-entrypoint-initdb.d`
- Scripts SQL trong thư mục này sẽ tự động chạy khi MySQL khởi động lần đầu

## 🛑 Dừng Containers

```cmd
# Dừng và xóa containers
docker-compose down

# Dừng containers nhưng giữ lại volumes
docker-compose down -v
```

## 🗑️ Xóa Tất Cả (bao gồm data)

```cmd
# Xóa containers, networks, và volumes
docker-compose down -v

# Xóa thư mục mysql-data nếu cần
rmdir /s /q mysql-data
```

## 🔍 Kiểm Tra Kết Nối MySQL từ Host

```cmd
# Sử dụng MySQL client
mysql -h 127.0.0.1 -u root -p
# Nhập password: root123
```

Sau đó chạy:
```sql
USE springbootdb;
SELECT * FROM users;
```

## 📊 Cấu Trúc Database

### Table: users
```sql
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20)
);
```

## 🐛 Troubleshooting

### Container không khởi động
```cmd
docker-compose logs mysql
docker-compose logs springboot
```

### MySQL không thể kết nối
- Chờ MySQL khởi động xong (khoảng 30 giây)
- Kiểm tra port 3306 có bị chiếm không

### Dữ liệu không được lưu
- Kiểm tra thư mục `./mysql-data` có quyền ghi
- Chắc chắn rằng volume được mount đúng trong docker-compose.yml

### Rebuild image
```cmd
docker-compose up -d --build
```

## 📝 Ghi Chú Quan Trọng

1. **Network**: SpringBoot và MySQL sử dụng service name `mysql` để giao tiếp (không dùng localhost)
2. **Health Check**: MySQL được cấu hình health check để đảm bảo nó sẵn sàng trước khi SpringBoot kết nối
3. **Auto DDL**: Hibernate được cấu hình với `ddl-auto=update` nên tự động tạo/cập nhật tables
4. **Data Persistence**: Dữ liệu được lưu trong thư mục `./mysql-data` và sẽ tồn tại sau khi container bị xóa

