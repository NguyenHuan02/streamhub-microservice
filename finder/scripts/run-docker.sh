#!/bin/bash

# Thư mục chứa script và thư mục gốc của project
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$DIR"

case "$1" in
  stop)
    echo "==== Đang dừng các container Docker (PostgreSQL, Redis, RabbitMQ) ===="
    docker compose down
    ;;
  status)
    echo "==== Trạng thái các container Docker ===="
    docker compose ps
    ;;
  restart)
    echo "==== Đang khởi động lại các container Docker ===="
    docker compose down && docker compose up -d
    ;;
  *)
    echo "==== Đang khởi chạy các container Docker (PostgreSQL, Redis, RabbitMQ) ===="
    docker compose up -d
    echo ""
    echo "==== Trạng thái hiện tại ===="
    docker compose ps
    ;;
esac
