	docker-compose down

restart:
	@echo "Khởi động lại containers..."
	docker-compose restart
	sleep 3
	docker-compose ps

logs:
	docker-compose logs -f springboot

logs-db:
	docker-compose logs -f mysql

ps:
	docker-compose ps

build:
	@echo "Build lại image SpringBoot..."
	docker-compose up -d --build

clean:
	@echo "Xóa containers, networks, và volumes..."
	docker-compose down -v
	@echo "Xóa thư mục dữ liệu MySQL..."
	rm -rf mysql-data

shell:
	docker exec -it mysql-db mysql -u root -proot123

test:
	@echo "Testing API Endpoints..."
	@echo ""
	@echo "1. Health Check:"
	curl http://localhost:8080/health
	@echo ""
	@echo ""
	@echo "2. Home:"
	curl http://localhost:8080/
	@echo ""
	@echo ""
	@echo "3. Get all users:"
	curl http://localhost:8080/api/users
	@echo ""
	@echo ""
	@echo "Test hoàn tất!"
# Makefile để quản lý Docker containers (sử dụng cho Windows với Git Bash)

.PHONY: help up down logs logs-db ps build clean restart shell test

help:
	@echo "========================================"
	@echo "  Docker Management Commands"
	@echo "========================================"
	@echo ""
	@echo "make up           - Khởi động tất cả containers"
	@echo "make down         - Dừng tất cả containers"
	@echo "make restart      - Khởi động lại containers"
	@echo "make logs         - Xem logs SpringBoot"
	@echo "make logs-db      - Xem logs MySQL"
	@echo "make ps           - Xem danh sách containers"
	@echo "make build        - Build lại image SpringBoot"
	@echo "make clean        - Xóa containers và volumes"
	@echo "make shell        - Vào shell của MySQL"
	@echo "make test         - Test API endpoints"
	@echo ""

up:
	@echo "Khởi động containers..."
	docker-compose up -d
	@echo "Chờ 5 giây..."
	sleep 5
	docker-compose ps

down:
	@echo "Dừng containers..."

