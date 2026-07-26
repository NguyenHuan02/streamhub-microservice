# Video Streaming Microservices Ecosystem

Welcome to the **Video Streaming Microservices Ecosystem**, a refactored high-performance platform for video streaming, video content management, user authorization, and system management.

---

## 🛠️ Tech Stack & Architecture

- **Backend:** Java 17, Spring Boot 3.2.0, Spring Security 6 (JJWT), Spring Cloud Gateway.
- **Databases:** PostgreSQL (`ecomer_users` on 5432, `ecomer_products` / videos on 5433).
- **Caching & Event Broker:** Redis Cache (TTL 10m), RabbitMQ Exchange.
- **Frontend:** Angular 18 (Standalone Components, Signals, Bootstrap 5, FontAwesome, Chart.js).

---

## 🏗️ Microservices Inventory

1. **API Gateway (`api-gateway` - Port 8080):**
   - Routes `/api/v1/auth/**`, `/api/v1/users/**` $\rightarrow$ User Management Service (8081).
   - Routes `/api/v1/videos/**`, `/api/v1/categories/**` $\rightarrow$ Video Management Service (8082).
2. **User Management Service (`user-management-service` - Port 8081):**
   - Authentication (Login, Register, JWT Refresh), User Administration, Redis caching, RabbitMQ event lifecycle.
3. **Video Management Service (`product-management-service` - Port 8082):**
   - Video CRUD, Video view tracking, Category management, Thumbnail file upload and serving, Search & Category filtering.

---

## 🚀 How to Run

1. **Start Infrastructure:**
   ```bash
   docker-compose up -d
   ```
2. **Start Services:**
   ```bash
   ./manage.sh start
   ```
3. **Check Status:**
   ```bash
   ./manage.sh status
   ```
# streamhub-microservice
