#!/usr/bin/env bash
# =============================================================================
# SmartStay Microservices Hardware-Aware Resource Launcher
# Usage:
#   ./scripts/start-services.sh start [eco|balanced|high] [service-name]
#   ./scripts/start-services.sh stop  [service-name]
#   ./scripts/start-services.sh status
# =============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$ROOT_DIR/finder/logs"
PID_DIR="$ROOT_DIR/.pids"
mkdir -p "$LOG_DIR" "$PID_DIR"

# Detect physical RAM (MB)
detect_ram_mb() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    echo $(( $(sysctl -n hw.memsize) / 1024 / 1024 ))
  else
    awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo
  fi
}

TOTAL_RAM_MB="$(detect_ram_mb)"
PROFILE="${2:-balanced}"

scale_mb() {
  local base_16g="$1"
  local factor=100
  case "$PROFILE" in
    eco)      factor=75 ;;
    balanced) factor=100 ;;
    high)     factor=140 ;;
  esac
  # Adjust linearly for host RAM relative to 16384 MB (clamped 0.6x..2.0x)
  local hw_pct=$(( TOTAL_RAM_MB * 100 / 16384 ))
  (( hw_pct < 60 )) && hw_pct=60
  (( hw_pct > 200 )) && hw_pct=200
  local val=$(( (base_16g * factor / 100) * hw_pct / 100 ))
  (( val < 48 )) && val=48
  echo "$val"
}

SERVICES=(
  "api-gateway:8080:64:256:112"
  "user-management-service:8081:96:320:128"
  "product-management-service:8082:128:512:160"
  "notification-service:8083:64:224:112"
  "payment-service:8084:96:320:128"
  "job-service:8085:64:256:128"
  "finder-service:8086:48:160:96"
  "location-service:8087:64:192:112"
)

start_one() {
  local entry="$1"
  IFS=':' read -r svc port base_min base_max meta <<< "$entry"
  local min_mb="$(scale_mb "$base_min")"
  local max_mb="$(scale_mb "$base_max")"
  (( min_mb > max_mb )) && min_mb="$max_mb"
  local jvm_args="-Xms${min_mb}m -Xmx${max_mb}m -XX:MaxMetaspaceSize=${meta}m -XX:+UseG1GC -XX:MaxGCPauseMillis=100 -XX:SoftRefLRUPolicyMSPerMB=0"
  local pid_file="$PID_DIR/${svc}.pid"

  if [[ -f "$pid_file" ]] && kill -0 "$(cat "$pid_file")" 2>/dev/null; then
    echo "[SKIP] $svc (:$port) đã đang chạy (PID $(cat "$pid_file"))"
    return
  fi

  echo "[START] $svc (:$port) | RAM Min/Max: ${min_mb}MB / ${max_mb}MB (Metaspace ${meta}MB) | Profile=$PROFILE | Host=${TOTAL_RAM_MB}MB"
  nohup mvn -f "$ROOT_DIR/$svc/pom.xml" spring-boot:run \
    -Dspring-boot.run.jvmArguments="$jvm_args" \
    > "$LOG_DIR/${svc}.log" 2>&1 &
  echo $! > "$pid_file"
}

stop_one() {
  local svc="$1"
  local pid_file="$PID_DIR/${svc}.pid"
  if [[ -f "$pid_file" ]]; then
    local pid="$(cat "$pid_file")"
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true
      echo "[STOP] $svc (PID $pid)"
    fi
    rm -f "$pid_file"
  else
    echo "[INFO] $svc không có PID đang chạy qua script"
  fi
}

CMD="${1:-status}"
TARGET="${3:-}"
[[ "$CMD" == "stop" ]] && TARGET="${2:-}"

case "$CMD" in
  start)
    echo "=== Host Hardware: ${TOTAL_RAM_MB} MB RAM | Profile: ${PROFILE} ==="
    for entry in "${SERVICES[@]}"; do
      svc="${entry%%:*}"
      if [[ -z "$TARGET" || "$TARGET" == "$svc" ]]; then
        start_one "$entry"
      fi
    done
    ;;
  stop)
    for entry in "${SERVICES[@]}"; do
      svc="${entry%%:*}"
      if [[ -z "$TARGET" || "$TARGET" == "$svc" ]]; then
        stop_one "$svc"
      fi
    done
    ;;
  status)
    echo "=== SmartStay Microservices Status (Host RAM: ${TOTAL_RAM_MB} MB) ==="
    for entry in "${SERVICES[@]}"; do
      IFS=':' read -r svc port base_min base_max meta <<< "$entry"
      if lsof -iTCP:"$port" -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo "  [ONLINE ] $svc (:$port) — Target Min/Max: ${base_min}MB/${base_max}MB"
      else
        echo "  [OFFLINE] $svc (:$port) — Target Min/Max: ${base_min}MB/${base_max}MB"
      fi
    done
    ;;
  *)
    echo "Usage: $0 {start [eco|balanced|high] [service]|stop [service]|status}"
    exit 1
    ;;
esac
