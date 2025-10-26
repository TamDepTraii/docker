- Defines volumes, networks, ports
- Environment variables
- Health checks and dependencies
- **Key features**:
  - Bind mounts for data persistence
  - Service networking
  - Wait for MySQL before starting SpringBoot

#### `.dockerignore`
- Specifies files to exclude from Docker build
- Reduces build context and image size
- Similar to `.gitignore` but for Docker

---

### Configuration Files

#### `.env`
- Environment variables for docker-compose
- Database credentials
- Application settings
- Load automatically by docker-compose

#### `.gitignore`
- Specifies files to ignore in Git
- Excludes build artifacts, IDE files, data
- Prevents committing sensitive data

---

### Data Files

#### `mysql-init/init.sql`
- SQL script executed on first MySQL startup
- Creates tables and inserts sample data
- Mounted via bind mount
- Runs automatically by MySQL entrypoint

#### `mysql-data/`
- Volume for MySQL data persistence
- Created automatically on first run
- Contains database files and logs
- **NOT committed to Git** (in .gitignore)

---

### Script Files

#### `quickstart.bat` (Windows)
- Quick start automation script
- Checks Docker installation
- Builds image
- Starts containers
- Tests services
- Shows status and endpoints

#### `docker-manage.bat` (Windows)
- Container management utility
- Subcommands:
  - `up` - Start containers
  - `down` - Stop containers
  - `logs` - View logs
  - `ps` - List containers
  - `build` - Build image
  - `clean` - Remove all
  - `restart` - Restart containers
  - `shell` - Enter MySQL shell

#### `Makefile` (Linux/Mac/Git Bash)
- Similar to docker-manage.bat but for Unix-like systems
- Make commands instead of batch commands

---

### Documentation Files

#### `README.md`
- Main project documentation
- Installation and usage instructions
- Quick start guide
- API endpoints overview
- Troubleshooting tips

#### `DATA_MOUNTING_GUIDE.md`
- In-depth data persistence guide
- Explains bind mounts vs volumes
- Data lifecycle explanation
- Backup and restore procedures
- Best practices

#### `API_TESTING_GUIDE.md`
- Comprehensive API testing guide
- Examples using curl, PowerShell, Postman
- Test scenarios and responses
- Common issues and solutions

#### `DOCKER_BUILD_GUIDE.md`
- Docker image building details
- Build optimization techniques
- Deployment strategies
- Image registry operations
- Performance tuning

#### `PROJECT_STRUCTURE.md`
- This file - project overview
- File descriptions
- Architecture explanation

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        Docker Host                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────────────┐      ┌──────────────────────┐    │
│  │  SpringBoot Container │      │  MySQL Container     │    │
│  ├──────────────────────┤      ├──────────────────────┤    │
│  │ Port: 8080          │      │ Port: 3306           │    │
│  │ App: springboot-app │      │ DB: springbootdb     │    │
│  │                      │      │                      │    │
│  │ /api/users ────────────────► mysql:3306           │    │
│  │                      │      │                      │    │
│  │ Spring Boot          │      │ MySQL 8.0            │    │
│  │ JRE Alpine           │      │ Alpine Base          │    │
│  └──────────────────────┘      └──────────────────────┘    │
│         │                              │                    │
│         │                              │                    │
│         └──────────────┬───────────────┘                    │
│                        │                                    │
│              Shared Network Bridge                          │
│              (springboot-network)                           │
│                                                              │
│  Bind Mounts:                                              │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ ./mysql-data  ◄──────► /var/lib/mysql              │  │
│  │ ./mysql-init  ◄──────► /docker-entrypoint-initdb.d │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                              │
                 ┌────────────┘
                 │
          Host Machine
       (localhost:8080)
       (localhost:3306)
```

---

## 🔄 Data Flow

### 1. Application Startup
```
Dockerfile
    ↓
Maven Build (pom.xml)
    ↓
Docker Image Creation
    ↓
Docker Container Start
    ↓
Spring Boot Initialization
    ↓
Connect to MySQL
    ↓
Hibernate DDL (application.properties)
    ↓
Create Tables (if not exists)
    ↓
Application Ready
```

### 2. Request/Response Flow
```
Client (Browser/curl)
    ↓ HTTP Request
User API (localhost:8080/api/users)
    ↓
SpringBoot Container (UserController)
    ↓
Spring Data JPA (UserRepository)
    ↓
Hibernate ORM (User Entity)
    ↓
MySQL JDBC Driver
    ↓
MySQL Container (springbootdb.users)
    ↓
Data Retrieved/Updated
    ↓
Response JSON
    ↓ HTTP Response
Client (Browser/curl)
```

### 3. Data Persistence
```
MySQL Container
    ↓ Write Data
/var/lib/mysql (Container Path)
    ↓ Bind Mount
./mysql-data (Host Path)
    ↓ Data Files
springbootdb/users.ibd
    ↓
Host Machine File System
```

---

## 🔐 Security Considerations

### Current Implementation
- ✅ Non-root user (`spring`) runs the app
- ✅ Minimal base image (Alpine JRE)
- ✅ Multi-stage build (no build tools in final image)
- ✅ Environment variables for secrets (.env)

### Recommended Improvements for Production
```
1. Use secrets management (Docker Secrets, Kubernetes)
2. Don't hardcode passwords in .env
3. Use HTTPS/TLS for API
4. Implement authentication/authorization
5. Network isolation
6. Regular security scanning
7. Resource limits
```

---

## 🚀 Deployment Scenarios

### Development (Local)
```bash
docker-compose up -d
```
- Direct file access
- Hot reload (if enabled)
- Full logs visible

### Testing
```bash
docker build -t app:test .
docker-compose -f docker-compose.test.yml up -d
```
- Isolated environment
- Test data
- Cleanup after tests

### Staging
```bash
docker build -t app:staging .
docker run --name app-staging app:staging
```
- Close to production
- Performance testing
- Integration testing

### Production
```bash
docker tag app:1.0 registry/app:1.0
docker push registry/app:1.0
# Deploy via Kubernetes/Docker Swarm
```
- High availability
- Load balancing
- Monitoring

---

## 📊 Key Metrics & Performance

### Image Size
- Full image: ~150MB
- Without multi-stage: ~500MB+
- Savings: 70% reduction

### Startup Time
- MySQL: ~15-30 seconds
- SpringBoot: ~10-20 seconds
- Total: ~30-50 seconds

### Database
- Table: `users`
- Columns: 4 (id, name, email, phone)
- Sample data: 3 rows from init.sql

---

## 🔧 Customization Guide

### Change Database Name
```yaml
# docker-compose.yml
MYSQL_DATABASE: mydatabase

# application.properties
spring.datasource.url=jdbc:mysql://mysql:3306/mydatabase
```

### Change Ports
```yaml
# docker-compose.yml
ports:
  - "9999:8080"  # SpringBoot: 9999
  - "3307:3306"  # MySQL: 3307
```

### Add More Entities
```java
// Create new Entity class
@Entity
@Table(name = "products")
public class Product { ... }

// Create Repository
@Repository
public interface ProductRepository extends JpaRepository<Product, Long> { }

// Create Controller
@RestController
@RequestMapping("/api/products")
public class ProductController { ... }
```

### Use Different MySQL Version
```yaml
# docker-compose.yml
image: mysql:5.7  # or 8.0, 8.1, etc
```

### Add Environment-Specific Config
```
# Create new docker-compose files
docker-compose.yml       # Base
docker-compose.dev.yml   # Development
docker-compose.prod.yml  # Production

# Run specific config
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up
```

---

## 📚 Related Documentation

- [README.md](./README.md) - Quick start and overview
- [DATA_MOUNTING_GUIDE.md](./DATA_MOUNTING_GUIDE.md) - Data persistence
- [API_TESTING_GUIDE.md](./API_TESTING_GUIDE.md) - Testing endpoints
- [DOCKER_BUILD_GUIDE.md](./DOCKER_BUILD_GUIDE.md) - Docker details

---

## ✅ Quick Checklist

- [ ] Docker Desktop installed
- [ ] Project structure reviewed
- [ ] .env file configured
- [ ] docker-compose.yml reviewed
- [ ] Dockerfile understood
- [ ] Source code reviewed
- [ ] Run `quickstart.bat` or `docker-compose up -d`
- [ ] Test API endpoints
- [ ] Verify data in MySQL
- [ ] Read documentation

---

## 🎯 Next Steps

1. **Run the application**
   ```bash
   docker-compose up -d
   ```

2. **Test the API**
   ```bash
   curl http://localhost:8080/api/users
   ```

3. **Monitor the logs**
   ```bash
   docker-compose logs -f
   ```

4. **Access MySQL**
   ```bash
   docker exec -it mysql-db mysql -u root -proot123
   ```

5. **Make changes**
   - Edit source code
   - Rebuild: `docker-compose up -d --build`
   - Redeploy

6. **Review documentation**
   - Refer to guides as needed
   - Customize for your needs
# 📚 Project Structure & Files Guide

## 📁 Cấu Trúc Dự Án

```
docker_no_install_needed/
│
├── 📄 Dockerfile                      # Multi-stage Docker build file
├── 📄 docker-compose.yml              # Orchestrate SpringBoot + MySQL
├── 📄 pom.xml                         # Maven project configuration
├── 📄 .dockerignore                   # Files to ignore in Docker build
├── 📄 .gitignore                      # Files to ignore in Git
├── 📄 .env                            # Environment variables
│
├── 🚀 quickstart.bat                  # Quick start script (Windows)
├── 🛠️  docker-manage.bat               # Container management commands
│
├── 📖 README.md                       # Main documentation
├── 📖 DATA_MOUNTING_GUIDE.md          # Data persistence guide
├── 📖 API_TESTING_GUIDE.md            # API testing examples
├── 📖 DOCKER_BUILD_GUIDE.md           # Docker image building guide
├── 📖 PROJECT_STRUCTURE.md            # This file
│
├── 📂 src/                            # Source code
│   └── main/
│       ├── java/com/example/docker/
│       │   ├── Application.java       # Main Spring Boot app
│       │   ├── User.java              # User entity
│       │   ├── UserRepository.java    # JPA repository
│       │   └── UserController.java    # REST controller
│       └── resources/
│           └── application.properties # Application configuration
│
├── 📂 mysql-data/                     # MySQL data volume (created at runtime)
│   └── springbootdb/                  # Database files
│
├── 📂 mysql-init/                     # MySQL initialization scripts
│   └── init.sql                       # Initial data & schema
│
└── 📂 target/                         # Build output (created by Maven)
    └── classes/
```

---

## 📋 File Descriptions

### Core Application Files

#### `pom.xml`
- Maven project configuration
- Defines dependencies (Spring Boot, MySQL, JPA, Lombok)
- Build plugins and properties
- **Key Dependencies**:
  - `spring-boot-starter-web` - Web framework
  - `spring-boot-starter-data-jpa` - Database ORM
  - `mysql-connector-j` - MySQL JDBC driver
  - `lombok` - Reduce boilerplate code

#### `src/main/java/com/example/docker/Application.java`
- Main Spring Boot application class
- Contains health check endpoints
- Entry point for the application
- **Endpoints**: `/`, `/health`

#### `src/main/java/com/example/docker/User.java`
- JPA Entity representing users table
- Fields: `id`, `name`, `email`, `phone`
- Uses Lombok for getters/setters
- Maps to database table `users`

#### `src/main/java/com/example/docker/UserRepository.java`
- Spring Data JPA repository
- Provides CRUD operations
- Extends `JpaRepository<User, Long>`
- Automatically implements basic queries

#### `src/main/java/com/example/docker/UserController.java`
- REST API controller
- Handles HTTP requests/responses
- **Endpoints**:
  - GET `/api/users` - List all users
  - GET `/api/users/{id}` - Get user by ID
  - POST `/api/users` - Create user
  - PUT `/api/users/{id}` - Update user
  - DELETE `/api/users/{id}` - Delete user

#### `src/main/resources/application.properties`
- Spring Boot configuration
- Database connection settings
- JPA/Hibernate configuration
- Server port configuration

---

### Docker Files

#### `Dockerfile`
- Multi-stage build file
- **Stage 1 (Builder)**: Build JAR with Maven
- **Stage 2 (Runtime)**: Run JAR with JRE Alpine
- Optimizes image size and security
- User runs as non-root `spring`

#### `docker-compose.yml`
- Orchestrates two services: MySQL and SpringBoot

