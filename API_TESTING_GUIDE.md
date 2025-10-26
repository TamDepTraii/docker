# 🧪 API Testing Guide

## Các Cách Test API

### 1. Sử dụng curl (Command Line)

#### Health Check
```bash
curl http://localhost:8080/health
```

#### Home Endpoint
```bash
curl http://localhost:8080/
```

#### Lấy Danh Sách Tất Cả Users
```bash
curl http://localhost:8080/api/users
```

#### Lấy User Theo ID
```bash
curl http://localhost:8080/api/users/1
```

#### Tạo User Mới
```bash
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Nguyen Van D",
    "email": "nguyenvand@example.com",
    "phone": "0909090909"
  }'
```

#### Cập Nhật User
```bash
curl -X PUT http://localhost:8080/api/users/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Updated Name",
    "email": "updated@example.com",
    "phone": "0111111111"
  }'
```

#### Xóa User
```bash
curl -X DELETE http://localhost:8080/api/users/1
```

---

### 2. Sử dụng PowerShell (Windows)

#### Health Check
```powershell
Invoke-WebRequest -Uri http://localhost:8080/health
```

#### Lấy Danh Sách Users
```powershell
Invoke-WebRequest -Uri http://localhost:8080/api/users | ConvertFrom-Json
```

#### Tạo User Mới
```powershell
$body = @{
    name = "Pham Van E"
    email = "phamvane@example.com"
    phone = "0888888888"
} | ConvertTo-Json

Invoke-WebRequest -Uri http://localhost:8080/api/users `
  -Method POST `
  -ContentType "application/json" `
  -Body $body
```

#### Cập Nhật User
```powershell
$body = @{
    name = "New Name"
    email = "newemail@example.com"
    phone = "0777777777"
} | ConvertTo-Json

Invoke-WebRequest -Uri http://localhost:8080/api/users/1 `
  -Method PUT `
  -ContentType "application/json" `
  -Body $body
```

#### Xóa User
```powershell
Invoke-WebRequest -Uri http://localhost:8080/api/users/1 -Method DELETE
```

---

### 3. Sử dụng Postman

1. **Download Postman** từ https://www.postman.com/downloads/

2. **Tạo Requests**:

#### GET - Lấy Danh Sách Users
- **Method**: GET
- **URL**: `http://localhost:8080/api/users`
- **Headers**: (không cần)
- **Body**: (không cần)

#### POST - Tạo User Mới
- **Method**: POST
- **URL**: `http://localhost:8080/api/users`
- **Headers**: `Content-Type: application/json`
- **Body** (raw JSON):
```json
{
  "name": "Nguyen Van F",
  "email": "nguyvanf@example.com",
  "phone": "0666666666"
}
```

#### PUT - Cập Nhật User
- **Method**: PUT
- **URL**: `http://localhost:8080/api/users/1`
- **Headers**: `Content-Type: application/json`
- **Body** (raw JSON):
```json
{
  "name": "Updated User",
  "email": "updated@example.com",
  "phone": "0555555555"
}
```

#### DELETE - Xóa User
- **Method**: DELETE
- **URL**: `http://localhost:8080/api/users/1`
- **Headers**: (không cần)
- **Body**: (không cần)

---

### 4. Sử dụng VS Code REST Client Extension

1. **Cài đặt Extension**: "REST Client" bởi Huachao Mao

2. **Tạo file** `test.http`:

```http
### Variables
@baseUrl = http://localhost:8080
@userId = 1

### Health Check
GET {{baseUrl}}/health

### Home
GET {{baseUrl}}/

### Get All Users
GET {{baseUrl}}/api/users

### Get User By ID
GET {{baseUrl}}/api/users/{{userId}}

### Create New User
POST {{baseUrl}}/api/users
Content-Type: application/json

{
  "name": "Tran Van G",
  "email": "tranvang@example.com",
  "phone": "0444444444"
}

### Update User
PUT {{baseUrl}}/api/users/{{userId}}
Content-Type: application/json

{
  "name": "Updated Name",
  "email": "updated@example.com",
  "phone": "0333333333"
}

### Delete User
DELETE {{baseUrl}}/api/users/{{userId}}
```

3. **Cách Dùng**: Click "Send Request" trên mỗi endpoint

---

### 5. Kiểm Tra Database Trực Tiếp

#### Vào MySQL Shell
```bash
docker exec -it mysql-db mysql -u root -proot123
```

#### Chạy Queries
```sql
USE springbootdb;

-- Xem tất cả users
SELECT * FROM users;

-- Xem cấu trúc table
DESCRIBE users;

-- Đếm số lượng users
SELECT COUNT(*) FROM users;

-- Xem user cụ thể
SELECT * FROM users WHERE email = 'nguyenvana@example.com';
```

---

## 📝 Quy Trình Test Đầy Đủ

### 1. Khởi Động Ứng Dụng
```bash
docker-compose up -d
```

### 2. Chờ MySQL Sẵn Sàng (khoảng 30 giây)
```bash
docker-compose logs -f mysql
# Chờ đến khi thấy "ready for connections"
```

### 3. Test Endpoints
```bash
# Health Check
curl http://localhost:8080/health

# Lấy danh sách users (nên có 3 users mặc định)
curl http://localhost:8080/api/users

# Tạo user mới
curl -X POST http://localhost:8080/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","phone":"0123456789"}'

# Lấy danh sách lại (nên có 4 users)
curl http://localhost:8080/api/users
```

### 4. Kiểm Tra Database
```bash
docker exec -it mysql-db mysql -u root -proot123 -e "USE springbootdb; SELECT * FROM users;"
```

---

## 🔄 JSON Response Examples

### GET /api/users
```json
[
  {
    "id": 1,
    "name": "Nguyen Van A",
    "email": "nguyenvana@example.com",
    "phone": "0123456789"
  },
  {
    "id": 2,
    "name": "Tran Thi B",
    "email": "tranthib@example.com",
    "phone": "0987654321"
  }
]
```

### POST /api/users (Request)
```json
{
  "name": "New User",
  "email": "newuser@example.com",
  "phone": "0999999999"
}
```

### POST /api/users (Response)
```json
{
  "id": 4,
  "name": "New User",
  "email": "newuser@example.com",
  "phone": "0999999999"
}
```

---

## ⚠️ Common Issues

### Port 8080 Already in Use
```bash
# Tìm process sử dụng port 8080
netstat -ano | findstr :8080

# Kill process (Windows)
taskkill /PID <PID> /F
```

### Cannot Connect to MySQL
```bash
# Kiểm tra MySQL container logs
docker-compose logs mysql

# Chờ MySQL khởi động xong
docker-compose ps
# Chỉ khi Status là "healthy" mới có thể kết nối
```

### 404 Not Found Error
- Kiểm tra URL có đúng không (phân biệt chữ hoa/thường)
- Kiểm tra container có đang chạy không: `docker-compose ps`

### 500 Internal Server Error
```bash
# Xem logs
docker-compose logs springboot
```

---

## 📊 Expected Behavior

| Endpoint | Method | Status | Response |
|----------|--------|--------|----------|
| `/health` | GET | 200 | "Application is healthy" |
| `/` | GET | 200 | "Hello from Docker Spring Boot!..." |
| `/api/users` | GET | 200 | Array of users |
| `/api/users/1` | GET | 200 | Single user object |
| `/api/users/999` | GET | 404 | Not Found |
| `/api/users` | POST | 200 | Created user object |
| `/api/users/1` | PUT | 200 | Updated user object |
| `/api/users/1` | DELETE | 200 | (Empty body) |
| `/api/users/999` | DELETE | 404 | Not Found |

---

## 🎯 Quick Start Testing

```bash
# 1. Start containers
docker-compose up -d

# 2. Wait 30 seconds for MySQL
timeout /t 30

# 3. Test health
curl http://localhost:8080/health

# 4. Test API
curl http://localhost:8080/api/users

# 5. Check database
docker exec -it mysql-db mysql -u root -proot123 -e "USE springbootdb; SELECT * FROM users;"
```

