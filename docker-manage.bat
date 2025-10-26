@echo off
REM Script quản lý Docker containers cho SpringBoot + MySQL

setlocal enabledelayedexpansion

if "%1"=="" (
    echo.
    echo ========================================
    echo  Docker Management Script
    echo ========================================
    echo.
    echo Cach su dung: docker-manage.bat [lenh]
    echo.
    echo Cac lenh co san:
    echo   up       - Khoi dong tat ca containers
    echo   down     - Dung tat ca containers
    echo   logs     - Xem logs cua springboot
    echo   logs-db  - Xem logs cua MySQL
    echo   ps       - Xem danh sach containers
    echo   build    - Build lai image SpringBoot
    echo   clean    - Xoa containers va volumes
    echo   restart  - Khoi dong lai containers
    echo   shell    - Vao MySQL container shell
    echo.
    exit /b 0
)

if "%1"=="up" (
    echo.
    echo Khoi dong containers...
    docker-compose up -d
    timeout /t 5
    docker-compose ps
    exit /b 0
)

if "%1"=="down" (
    echo.
    echo Dung containers...
    docker-compose down
    exit /b 0
)

if "%1"=="logs" (
    echo.
    echo Xem logs SpringBoot (Nhan Ctrl+C de thoat)...
    docker-compose logs -f springboot
    exit /b 0
)

if "%1"=="logs-db" (
    echo.
    echo Xem logs MySQL (Nhan Ctrl+C de thoat)...
    docker-compose logs -f mysql
    exit /b 0
)

if "%1"=="ps" (
    echo.
    echo Danh sach containers:
    docker-compose ps
    exit /b 0
)

if "%1"=="build" (
    echo.
    echo Build lai image SpringBoot...
    docker-compose up -d --build
    exit /b 0
)

if "%1"=="clean" (
    echo.
    echo Xoa containers va volumes...
    docker-compose down -v
    if exist mysql-data (
        rmdir /s /q mysql-data
        echo Da xoa thu muc mysql-data
    )
    exit /b 0
)

if "%1"=="restart" (
    echo.
    echo Khoi dong lai containers...
    docker-compose restart
    timeout /t 3
    docker-compose ps
    exit /b 0
)

if "%1"=="shell" (
    echo.
    echo Vao MySQL container shell...
    docker exec -it mysql-db mysql -u root -proot123
    exit /b 0
)

echo Lenh khong hop le: %1
echo Hay chay "docker-manage.bat" de xem danh sach cac lenh co san.
exit /b 1

