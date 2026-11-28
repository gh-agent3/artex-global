#!/usr/bin/env bash
# Start a throwaway PostgreSQL for the db/server test suites.
# Usage: scripts/test-db.sh up|down|dsn
set -euo pipefail

NAME=artex-test-pg
PORT=55433
DSN="postgres://artex:artex@127.0.0.1:${PORT}/artex?sslmode=disable"

case "${1:-}" in
  up)
    if docker ps --format '{{.Names}}' | grep -q "^${NAME}$"; then
      echo "already running"
    else
      docker run -d --rm --name "$NAME" \
        -e POSTGRES_PASSWORD=artex -e POSTGRES_USER=artex -e POSTGRES_DB=artex \
        -p 127.0.0.1:${PORT}:5432 postgres:16-alpine >/dev/null
      echo "waiting for pg..."
      for i in $(seq 1 30); do
        if docker exec "$NAME" pg_isready -U artex -d artex >/dev/null 2>&1; then
          echo "ready"
          exit 0
        fi
        sleep 1
      done
      echo "pg did not become ready in 30s" >&2
      exit 1
    fi
    ;;
  down)
    docker rm -f "$NAME" >/dev/null 2>&1 || true
    echo "stopped"
    ;;
  dsn)
    echo "$DSN"
    ;;
  *)
    echo "usage: $0 up|down|dsn" >&2
    exit 2
    ;;
esac
