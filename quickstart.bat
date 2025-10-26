@echo off
REM Quick Start Script for Docker SpringBoot + MySQL

echo.
echo ========================================
echo  Docker SpringBoot + MySQL Quick Start
echo ========================================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not installed or not in PATH!
    echo Please install Docker Desktop from https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo [1/5] Docker found:
docker --version

echo.
echo [2/5] Building Docker image...
docker build -t springboot-mysql-app:1.0 .
if errorlevel 1 (
    echo ERROR: Failed to build Docker image!
    pause
    exit /b 1
)

echo.
echo [3/5] Starting containers with docker-compose...
docker-compose up -d
if errorlevel 1 (
    echo ERROR: Failed to start containers!
    pause
    exit /b 1
)

echo.
echo [4/5] Waiting for services to be ready (30 seconds)...
timeout /t 30 /nobreak

echo.
echo [5/5] Testing connection...

REM Test health endpoint
for /f %%a in ('curl -s -o /dev/null -w "%%{http_code}" http://localhost:8080/health') do (
    if "%%a"=="200" (
        echo.
        echo ========================================
        echo  SUCCESS! All services are running!
        echo ========================================
        echo.
        echo Available endpoints:
        echo   - Home:      http://localhost:8080/
        echo   - Health:    http://localhost:8080/health
        echo   - API:       http://localhost:8080/api/users
        echo.
        echo Docker Status:
        docker-compose ps
        echo.
        echo Next steps:
        echo   1. Open http://localhost:8080/api/users in browser
        echo   2. Create a new user with POST request
        echo   3. Or run: docker-manage.bat test
        echo.
        pause
        exit /b 0
    )
)

echo ERROR: Services failed to start properly!
echo Checking logs...
docker-compose logs
pause
exit /b 1
- Tự động build image SpringBoot
- Khởi động cả MySQL và SpringBoot containers
- Sử dụng docker-compose.yml

### Cách 2: Build Image Trực Tiếp
```bash
# Build image với tag
docker build -t springboot-mysql-app:1.0 .

# Xem image vừa build
docker images | grep springboot

# Run container từ image
docker run -d \
  --name springboot-app \
  -p 8080:8080 \
  --link mysql-db:mysql \
  springboot-mysql-app:1.0
```

### Cách 3: Build với Tùy Chỉnh
```bash
# Build với tag chi tiết
docker build \
  -t myregistry/springboot-mysql-app:1.0 \
  -t myregistry/springboot-mysql-app:latest \
  .

# Build với build arguments
docker build \
  --build-arg JAVA_VERSION=17 \
  -t springboot-mysql-app:1.0 \
  .
```

---

## 2. Dockerfile Explanation

```dockerfile
# Stage 1: Builder
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q -e -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -q -DskipTests package

# Stage 2: Runtime
FROM eclipse-temurin:17-jre-alpine
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["sh","-c","java -jar /app/app.jar"]
```

### Chi Tiết:

**Stage 1 - Builder (Không được đưa vào final image)**:
- `FROM maven:3.9-eclipse-temurin-17 AS builder` - Sử dụng Maven image để build
- `COPY pom.xml .` - Copy file pom.xml
- `RUN mvn ... dependency:go-offline` - Download dependencies
- `COPY src ./src` - Copy source code
- `RUN mvn ... package` - Build jar file

**Stage 2 - Runtime (Final image)**:
- `FROM eclipse-temurin:17-jre-alpine` - Sử dụng JRE Alpine (nhỏ gọn)
- `RUN addgroup ... adduser ...` - Tạo user spring (security)
- `USER spring:spring` - Chạy app với user spring (không phải root)
- `COPY --from=builder ...` - Copy jar từ builder stage
- `EXPOSE 8080` - Khai báo port
- `ENTRYPOINT` - Khởi chạy ứng dụng

### Lợi Ích:
- **Multi-stage build**: Final image chỉ chứa runtime, không chứa build tools
- **Nhỏ gọn**: Image size ~150MB thay vì ~500MB
- **Bảo mật**: Chạy với user spring thay vì root
- **Alpine**: Base image nhỏ (~40MB)

---

## 3. Image Size Optimization

### Kiểm Tra Image Size
```bash
docker images springboot-mysql-app
```

### Ước Tính Size
- Maven builder stage: ~400MB
- JRE Alpine: ~40MB
- Spring Boot app jar: ~50MB
- **Total**: ~90-150MB

### Cách Giảm Size Thêm Nữa
```dockerfile
# Thêm vào Dockerfile để loại bỏ dependencies không cần thiết
RUN apk add --no-cache curl

# Hoặc sử dụng distroless image (còn nhỏ hơn)
FROM distroless/java17-debian11
COPY --from=builder /app/target/*.jar app.jar
ENTRYPOINT ["java", "-jar", "app.jar"]
```

---

## 4. Chạy Container

### Từ Docker Compose
```bash
docker-compose up -d
```

### Manual với Docker Run
```bash
# Khởi động MySQL trước
docker run -d \
  --name mysql-db \
  -e MYSQL_ROOT_PASSWORD=root123 \
  -e MYSQL_DATABASE=springbootdb \
  -p 3306:3306 \
  -v mysql-data:/var/lib/mysql \
  mysql:8.0

# Khởi động SpringBoot (sau khi MySQL sẵn sàng)
docker run -d \
  --name springboot-app \
  -p 8080:8080 \
  --link mysql-db:mysql \
  -e SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/springbootdb \
  -e SPRING_DATASOURCE_USERNAME=root \
  -e SPRING_DATASOURCE_PASSWORD=root123 \
  springboot-mysql-app:1.0
```

---

## 5. Container Management

### Xem Containers Đang Chạy
```bash
docker ps
```

### Xem Logs
```bash
# SpringBoot logs
docker logs -f springboot-app

# MySQL logs
docker logs -f mysql-db

# Follow logs in real-time
docker logs -f --tail=50 springboot-app
```

### Vào Container Shell
```bash
# Vào SpringBoot container
docker exec -it springboot-app sh

# Vào MySQL container
docker exec -it mysql-db bash
```

### Kiểm Tra Health
```bash
# Health check của container
docker inspect springboot-app | grep -A 5 "Health"

# Hoặc thử API
curl http://localhost:8080/health
```

### Stop/Restart Container
```bash
# Restart container
docker restart springboot-app

# Stop container
docker stop springboot-app

# Remove container
docker rm springboot-app
```

---

## 6. Push Image Lên Registry

### Chuẩn Bị
```bash
# Đăng nhập Docker Hub
docker login

# Hoặc đăng nhập Registry khác
docker login myregistry.com
```

### Push Image
```bash
# Tag image
docker tag springboot-mysql-app:1.0 username/springboot-mysql-app:1.0
docker tag springboot-mysql-app:1.0 username/springboot-mysql-app:latest

# Push lên Docker Hub
docker push username/springboot-mysql-app:1.0
docker push username/springboot-mysql-app:latest

# Hoặc push lên private registry
docker push myregistry.com/springboot-mysql-app:1.0
```

### Verify Push
```bash
# Xem trên Docker Hub
docker search username/springboot-mysql-app

# Hoặc verify trực tiếp
curl -s https://hub.docker.com/v2/repositories/username/springboot-mysql-app/tags
```

---

## 7. Pull & Run Image Từ Registry

### Pull Image
```bash
# Từ Docker Hub
docker pull username/springboot-mysql-app:1.0

# Từ Private Registry
docker pull myregistry.com/springboot-mysql-app:1.0
```

### Run
```bash
docker run -d \
  --name springboot-app \
  -p 8080:8080 \
  --link mysql-db:mysql \
  username/springboot-mysql-app:1.0
```

---

## 8. Troubleshooting

### Build Fails - "Out of Memory"
```bash
# Increase Docker memory allocation
docker run -m 2g ...

# Hoặc thêm Maven options
docker build \
  --build-arg MAVEN_OPTS="-Xmx512m" \
  .
```

### Build Slow
```bash
# Cache busting - rebuild từ scratch
docker build --no-cache -t springboot-mysql-app:1.0 .
```

### Container Crashes
```bash
# Kiểm tra logs
docker logs springboot-app

# Kiểm tra resources
docker stats springboot-app

# Kiểm tra network
docker network inspect springboot-network
```

### Port Already in Use
```bash
# Tìm process dùng port 8080
netstat -ano | findstr :8080

# Kill process (Windows)
taskkill /PID <PID> /F

# Hoặc dùng port khác
docker run -p 8888:8080 springboot-mysql-app:1.0
```

### Image Size Quá Lớn
```bash
# Kiểm tra layer sizes
docker history springboot-mysql-app:1.0

# Xóa unused images
docker image prune -a

# Xóa unused volumes
docker volume prune
```

---

## 9. Cleanup

### Xóa Containers
```bash
# Remove stopped containers
docker container prune

# Remove specific container
docker rm springboot-app
```

### Xóa Images
```bash
# Remove unused images
docker image prune

# Remove specific image
docker rmi springboot-mysql-app:1.0

# Force remove
docker rmi -f springboot-mysql-app:1.0
```

### Xóa Volumes
```bash
# Remove unused volumes
docker volume prune

# Remove specific volume
docker volume rm mysql-data
```

### Xóa Tất Cả
```bash
# Remove everything (containers, images, volumes, networks)
docker system prune -a --volumes
```

---

## 10. Best Practices

### Security
```dockerfile
# ✅ Chạy với non-root user
RUN useradd -m -u 1001 spring
USER spring

# ❌ Không nên
USER root
RUN chmod 777 /app
```

### Performance
```dockerfile
# ✅ Multi-stage build
FROM maven:... AS builder
...
FROM jre:...
COPY --from=builder ...

# ✅ Layer caching
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn package

# ❌ Không nên - mất cache
COPY . .
RUN mvn package
```

### Logging
```dockerfile
# ✅ Log output
ENTRYPOINT ["java", "-jar", "app.jar"]

# ❌ Không nên - silent
RUN java -jar app.jar > /dev/null 2>&1
```

### Health Check
```yaml
# docker-compose.yml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:8080/health"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 40s
```

---

## 11. Performance Tips

### Build Speed
```bash
# Sử dụng .dockerignore
# Cached layers
# Minimal dependencies

# Build-cache example
docker build -t app:v1 .
docker build -t app:v2 .  # Reuses cached layers
```

### Runtime Performance
```bash
# Allocate resources
docker run \
  -m 1024m \          # Memory limit
  --cpus 1 \          # CPU limit
  ...

# JVM tuning
docker run \
  -e JAVA_OPTS="-Xmx512m -Xms256m" \
  ...
```

---

## 12. Common Dockerfile Improvements

### Current Dockerfile
```dockerfile
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q -e -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -q -DskipTests package

FROM eclipse-temurin:17-jre-alpine
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["sh","-c","java -jar /app/app.jar"]
```

### Enhanced Version (Optional)
```dockerfile
# Build stage
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q -e -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -q -DskipTests clean package

# Runtime stage
FROM eclipse-temurin:17-jre-alpine
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring
WORKDIR /app

# Copy jar
COPY --from=builder /app/target/*.jar app.jar

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8080/health || exit 1

EXPOSE 8080

# Startup
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

---

## 13. Quick Reference

| Command | Purpose |
|---------|---------|
| `docker build -t app:1.0 .` | Build image |
| `docker-compose up -d --build` | Build and run with compose |
| `docker run -d -p 8080:8080 app:1.0` | Run container |
| `docker logs -f app` | View logs |
| `docker ps` | List running containers |
| `docker images` | List images |
| `docker exec -it app bash` | Enter container |
| `docker stop app` | Stop container |
| `docker rm app` | Remove container |
| `docker rmi app:1.0` | Remove image |
| `docker push user/app:1.0` | Push to registry |
| `docker pull user/app:1.0` | Pull from registry |

---

## 14. Deployment Strategy

### Development
```bash
docker-compose up -d
```

### Staging
```bash
# Build with version tag
docker build -t app:staging .

# Run with test data
docker-compose -f docker-compose.staging.yml up -d
```

### Production
```bash
# Build release image
docker build -t app:1.0 .
docker tag app:1.0 registry.com/app:1.0
docker tag app:1.0 registry.com/app:latest

# Push to registry
docker push registry.com/app:1.0
docker push registry.com/app:latest

# Deploy
docker pull registry.com/app:latest
docker run -d --name app registry.com/app:latest
```
# 🐳 Docker Image Building & Deployment Guide

## Tổng Quan

Project này sử dụng multi-stage build để tạo Docker image nhỏ gọn và hiệu quả.

---

## 1. Build Docker Image

### Cách 1: Sử dụng Docker Compose (Khuyến Nghị)
```bash
docker-compose up -d --build
```

