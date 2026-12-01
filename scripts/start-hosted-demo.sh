#!/usr/bin/env bash
set -eu

: "${JWT_SECRET:?Set JWT_SECRET}"
: "${DEMO_BUYER_PASSWORD:?Set DEMO_BUYER_PASSWORD}"
: "${DEMO_OPERATOR_PASSWORD:?Set DEMO_OPERATOR_PASSWORD}"

java -jar /app/auctionpro.jar &
api_pid=$!
/docker-entrypoint.sh nginx -g 'daemon off;' &
web_pid=$!

stop_services() {
    kill "$api_pid" "$web_pid" 2>/dev/null || true
    wait "$api_pid" "$web_pid" 2>/dev/null || true
}

trap stop_services EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
wait -n "$api_pid" "$web_pid"
