
# Linux/Mac
ls -la mysql-data/springbootdb/
```

## 5. Backup Dữ Liệu

### Backup Database
```cmd
# Dump database ra file SQL
docker exec mysql-db mysqldump -u root -proot123 springbootdb > backup.sql

# Hoặc backup cả thư mục
xcopy mysql-data backup-mysql-data /E /I /Y
```

### Restore Database
```cmd
# Từ file SQL
docker exec -i mysql-db mysql -u root -proot123 springbootdb < backup.sql

# Hoặc copy thư mục
xcopy backup-mysql-data mysql-data /E /I /Y
```

## 6. Xóa và Reset Dữ Liệu

### Xóa chỉ Containers (giữ dữ liệu)
```cmd
docker-compose down
```

### Xóa Containers và Volumes (xóa tất cả dữ liệu)
```cmd
docker-compose down -v
```

### Xóa Thư Mục mysql-data (Windows)
```cmd
rmdir /s /q mysql-data
```

### Xóa Thư Mục mysql-data (Linux/Mac)
```bash
rm -rf mysql-data
```

## 7. Cấu Hình Trong docker-compose.yml

```yaml
services:
  mysql:
    # ...
    volumes:
      # Bind Mount cho dữ liệu chính
      - ./mysql-data:/var/lib/mysql
      # Bind Mount cho initialization scripts
      - ./mysql-init:/docker-entrypoint-initdb.d
```

### Giải Thích:
- `./mysql-data:/var/lib/mysql` - Dữ liệu MySQL lưu trên host
- `./mysql-init:/docker-entrypoint-initdb.d` - Scripts chạy khi khởi động
- Cách viết: `host-path:container-path`

## 8. Troubleshooting

### Problem: "Cannot create directory" error
**Solution**: Kiểm tra quyền thư mục
```cmd
# Xóa thư mục cũ
rmdir /s /q mysql-data

# Khởi động lại - Docker sẽ tạo thư mục mới
docker-compose up -d
```

### Problem: Dữ liệu bị reset
**Nguyên nhân**: Thư mục `./mysql-data` bị xóa hoặc init scripts chạy lại
**Solution**: 
- Không xóa thư mục `./mysql-data` ngoài ý muốn
- Để khởi động lại từ init scripts: xóa `./mysql-data` trước khi chạy

### Problem: Performance chậm trên Windows
**Nguyên nhân**: File sharing qua Docker Desktop
**Solution**: 
- Sử dụng Named Volumes thay vì Bind Mounts
- Hoặc nâng cấp Docker Desktop resources

### Problem: Container không thể write vào mount
**Nguyên nhân**: Permission issues
**Solution**:
```cmd
# Kiểm tra quyền thư mục
icacls mysql-data

# Thêm quyền (nếu cần)
icacls mysql-data /grant:r Users:F
```

## 9. Best Practices

1. ✅ **Luôn backup dữ liệu** trước khi xóa containers
   ```cmd
   docker exec mysql-db mysqldump -u root -proot123 springbootdb > backup.sql
   ```

2. ✅ **Thêm .gitignore** để không commit dữ liệu
   ```
   mysql-data/
   ```

3. ✅ **Sử dụng environment variables** cho passwords
   ```yaml
   environment:
     MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
   ```

4. ✅ **Kiểm tra health** của MySQL trước SpringBoot connects
   ```yaml
   depends_on:
     mysql:
       condition: service_healthy
   ```

5. ✅ **Tạo init scripts** để tự động khởi tạo dữ liệu
   ```sql
   -- mysql-init/init.sql
   CREATE TABLE users (...);
   INSERT INTO users VALUES (...);
   ```

## 10. Commands Thường Dùng

```bash
# Kiểm tra status containers
docker-compose ps

# Xem logs MySQL
docker-compose logs -f mysql

# Vào MySQL shell
docker exec -it mysql-db mysql -u root -proot123

# Kiểm tra volumes
docker volume ls

# Kiểm tra bind mounts
docker inspect mysql-db | grep -A 10 "Mounts"

# Restart MySQL
docker-compose restart mysql

# Rebuild tất cả
docker-compose up -d --build
```

## 11. Tóm Tắt

| Thao tác | Lệnh | Kết quả |
|---------|------|--------|
| Chạy ứng dụng | `docker-compose up -d` | Containers khởi động, dữ liệu persist |
| Dừng ứng dụng | `docker-compose down` | Containers tắt, dữ liệu giữ lại |
| Reset dữ liệu | `rmdir mysql-data && docker-compose up -d` | Tạo database mới từ init scripts |
| Backup | `mysqldump ... > backup.sql` | Lưu database ra file |
| Restore | `mysql ... < backup.sql` | Khôi phục database từ file |

---

📌 **Lưu ý**: Dữ liệu trong `./mysql-data/` là dữ liệu thực tế được MySQL sử dụng. Nó không nên được commit vào Git. Thêm vào `.gitignore`:
```
mysql-data/
```
# 📦 Data Mounting - Hướng Dẫn Chi Tiết

## Tổng Quan

Project này sử dụng **Bind Mount** để lưu dữ liệu MySQL một cách persistent. Điều này cho phép dữ liệu được giữ lại ngay cả khi container bị xóa hoặc tắt đi.

## 1. Bind Mount vs Named Volume

### Bind Mount (Được sử dụng trong project)
```yaml
volumes:
  - ./mysql-data:/var/lib/mysql
```
- **Host Path**: `./mysql-data` (thư mục trên máy tính của bạn)
- **Container Path**: `/var/lib/mysql` (thư mục bên trong container)
- **Ưu điểm**: 
  - Dễ truy cập dữ liệu từ host
  - Dễ backup và restore
  - Dữ liệu được kiểm soát hoàn toàn
- **Nhược điểm**:
  - Performance có thể chậm hơn trên Windows/Mac

### Named Volume (Không sử dụng)
```yaml
volumes:
  mysql-data:
volumes:
  - mysql-data:/var/lib/mysql
```
- Docker tự quản lý vị trí lưu trữ
- Performance tốt hơn
- Khó truy cập trực tiếp từ host

## 2. Cấu Trúc Thư Mục Dữ Liệu

```
project-root/
├── mysql-data/              # Bind mount cho MySQL data
│   ├── mysql/
│   ├── performance_schema/
│   ├── information_schema/
│   └── springbootdb/        # Database của chúng ta
│       └── users.ibd        # Table data
├── mysql-init/              # Bind mount cho initialization scripts
│   └── init.sql
├── docker-compose.yml
├── Dockerfile
└── ...
```

## 3. Cách Hoạt Động

### Lần Đầu Tiên Chạy:
1. Docker Compose khởi động MySQL container
2. MySQL khởi tạo database `springbootdb`
3. Chạy tất cả SQL scripts từ `./mysql-init/` vào database
4. Dữ liệu được lưu vào `./mysql-data/springbootdb/`

### Lần Tiếp Theo:
1. Docker Compose khởi động MySQL container
2. MySQL phát hiện dữ liệu đã tồn tại trong `./mysql-data/`
3. Sử dụng dữ liệu hiện có (không chạy init scripts lại)

### Khi Container Bị Xóa:
```cmd
docker-compose down
```
- Container bị xóa nhưng thư mục `./mysql-data/` vẫn còn
- Dữ liệu được giữ lại

## 4. Kiểm Tra Dữ Liệu

### Cách 1: Từ Host Machine
```cmd
# Sử dụng MySQL Client
mysql -h 127.0.0.1 -u root -p -e "USE springbootdb; SELECT * FROM users;"

# Nhập password: root123
```

### Cách 2: Từ MySQL Container
```cmd
docker exec -it mysql-db mysql -u root -proot123 -e "USE springbootdb; SELECT * FROM users;"
```

### Cách 3: Từ SpringBoot API
```cmd
curl http://localhost:8080/api/users
```

### Cách 4: Xem Trực Tiếp File
```cmd
# Windows
dir mysql-data\springbootdb\

