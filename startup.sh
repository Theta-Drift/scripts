#!/usr/bin/env bash
# Starts the databases, monitoring and every Theta Drift app. Ctrl+C stops the apps.
set -e
cd "$(dirname "$0")/.."

trap 'trap - INT TERM EXIT; kill 0' INT TERM EXIT

# run <folder> <command...>: runs in the background, prefixing each log line with the folder
run() {
  local dir=$1; shift
  (cd "$dir" && "$@" 2>&1 | sed -l "s/^/[$dir] /") &
}

for dir in theta-drift-api yfinance-gateway theta-drift-monitoring; do
  (cd "$dir" && docker compose up -d --wait)
done

run yfinance-gateway   uv run yfinance-gateway
run quant-engine       uv run quant-engine
run fin-analysis-agent pnpm start:dev
run theta-drift-api    ./gradlew bootRun
run theta-drift-ui     pnpm start

wait
