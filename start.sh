#!/usr/bin/env bash
set -e

CMD=${1:-start}

case "$CMD" in
  start)
    HOST_IP=$(hostname -I | awk '{print $1}')
    export HOST_IP
    echo "Detected host IP: $HOST_IP"
    docker compose up -d
    ;;
  stop)
    docker compose down
    ;;
  restart)
    HOST_IP=$(hostname -I | awk '{print $1}')
    export HOST_IP
    echo "Detected host IP: $HOST_IP"
    docker compose down
    docker compose up -d
    ;;
  status)
    docker compose ps
    ;;
  clean)
    echo "⚠️  ВНИМАНИЕ: эта операция полностью удалит данные Kafka!"
    read -rp "Продолжить очистку (y/N)? " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
      echo "Останавливаем кластер и удаляем тома..."
      docker compose down -v
      echo "Удаляем dangling-тома (если остались)..."
      docker volume ls -q | grep -E 'kafka.*data' | xargs -r docker volume rm
      echo "✅ Очистка завершена. При следующем запуске кластер будет создан заново."
    else
      echo "Отменено пользователем."
    fi
    ;;
  *)
    echo "Usage: $0 {start|stop|restart|status|clean}"
    exit 1
    ;;
esac
