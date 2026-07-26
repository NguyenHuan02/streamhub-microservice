#!/bin/bash

# Configuration
BACKEND_DIR="/Users/huannguyen/Documents/streamhub-microservice"
FRONTEND_DIR="/Users/huannguyen/Documents/streamhub-ui"
LOG_DIR="$BACKEND_DIR/finder/logs"

mkdir -p "$LOG_DIR"

function check_port() {
    lsof -i :$1 >/dev/null 2>&1
    return $?
}

function start() {
    echo "==== Starting StreamHub Ecosystem ===="
    
    # 1. Start Docker containers
    echo "1. Starting Docker containers (PostgreSQL, Redis, RabbitMQ)..."
    cd "$BACKEND_DIR"
    docker-compose up -d
    
    # Wait for databases to be ready
    echo "Waiting for databases to be ready..."
    sleep 5
    
    # 2. Start Backend services
    echo "2. Starting Backend Services..."
    
    # User Management Service (8081)
    if check_port 8081; then
        echo "   - User Management Service (8081) is already running."
    else
        echo "   - Starting User Management Service (8081)..."
        cd "$BACKEND_DIR/user-management-service"
        nohup mvn spring-boot:run > "$LOG_DIR/user-service.log" 2>&1 &
    fi
    
    # Product Management Service (8082)
    if check_port 8082; then
        echo "   - Product Management Service (8082) is already running."
    else
        echo "   - Starting Product Management Service (8082)..."
        cd "$BACKEND_DIR/product-management-service"
        nohup mvn spring-boot:run > "$LOG_DIR/product-service.log" 2>&1 &
    fi
    
    # Notification Service (8083)
    if check_port 8083; then
        echo "   - Notification Service (8083) is already running."
    else
        echo "   - Starting Notification Service (8083)..."
        cd "$BACKEND_DIR/notification-service"
        nohup mvn spring-boot:run > "$LOG_DIR/notification-service.log" 2>&1 &
    fi
    
    # API Gateway (8080)
    if check_port 8080; then
        echo "   - API Gateway (8080) is already running."
    else
        echo "   - Starting API Gateway (8080)..."
        cd "$BACKEND_DIR/api-gateway"
        nohup mvn spring-boot:run > "$LOG_DIR/api-gateway.log" 2>&1 &
    fi
    
    # 3. Start Frontend service
    echo "3. Starting Frontend UI..."
    if check_port 4200; then
        echo "   - Frontend UI (4200) is already running."
    else
        echo "   - Starting Frontend (4200)..."
        cd "$FRONTEND_DIR"
        nohup npm start > "$LOG_DIR/frontend.log" 2>&1 &
    fi
    
    echo "==================================="
    echo "All services initiated. Check status with: ./manage.sh status"
    echo "View logs at: $LOG_DIR"
}

function stop() {
    echo "==== Stopping StreamHub Ecosystem ===="
    
    # Kill Java services on ports 8080, 8081, 8082, 8083
    for port in 8080 8081 8082 8083; do
        PID=$(lsof -t -i :$port)
        if [ ! -z "$PID" ]; then
            echo "Stopping service on port $port (PID: $PID)..."
            kill $PID
        fi
    done
    
    # Kill Frontend service on port 4200
    PID_FE=$(lsof -t -i :4200)
    if [ ! -z "$PID_FE" ]; then
        echo "Stopping frontend on port 4200 (PID: $PID_FE)..."
        kill $PID_FE
    fi
    
    echo "All services stopped."
    echo "==================================="
}

function status() {
    echo "==== StreamHub Ecosystem Status ===="
    
    # Docker status
    echo "Docker Containers:"
    cd "$BACKEND_DIR"
    docker-compose ps
    echo ""
    
    # Port status
    echo "Services:"
    if check_port 8080; then
        echo "   - [UP] API Gateway (Port 8080)"
    else
        echo "   - [DOWN] API Gateway (Port 8080)"
    fi
    
    if check_port 8081; then
        echo "   - [UP] User Management Service (Port 8081)"
    else
        echo "   - [DOWN] User Management Service (Port 8081)"
    fi
    
    if check_port 8082; then
        echo "   - [UP] Product Management Service (Port 8082)"
    else
        echo "   - [DOWN] Product Management Service (Port 8082)"
    fi
    
    if check_port 8083; then
        echo "   - [UP] Notification Service (Port 8083)"
    else
        echo "   - [DOWN] Notification Service (Port 8083)"
    fi
    
    if check_port 4200; then
        echo "   - [UP] Frontend UI (Port 4200)"
    else
        echo "   - [DOWN] Frontend UI (Port 4200)"
    fi
    echo "=================================="
}

case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    status)
        status
        ;;
    *)
        echo "Usage: $0 {start|stop|status}"
        exit 1
        ;;
esac
