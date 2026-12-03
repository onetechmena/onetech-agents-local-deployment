#!/usr/bin/env bash
# OneTech agent stack - first-time setup (Docker path). Free tools only.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || { cp .env.template .env; echo "Created .env from template."; }

echo "== Starting n8n + Ollama + Qdrant"
docker compose up -d

echo "== Waiting for Ollama"
until curl -sf http://localhost:11434/api/tags >/dev/null; do sleep 2; done

CHAT_MODEL=$(grep '^CHAT_MODEL=' .env | cut -d= -f2)
EMBEDDING_MODEL=$(grep '^EMBEDDING_MODEL=' .env | cut -d= -f2)
echo "== Pulling models: $CHAT_MODEL, $EMBEDDING_MODEL (one-time, several GB)"
docker exec $(docker compose ps -q ollama) ollama pull "$CHAT_MODEL"
docker exec $(docker compose ps -q ollama) ollama pull "$EMBEDDING_MODEL"

echo "== Waiting for n8n and Qdrant"
until curl -sf http://localhost:5678/healthz >/dev/null; do sleep 2; done
until curl -sf http://localhost:6333/healthz >/dev/null 2>&1 || curl -sf http://localhost:6333/ >/dev/null; do sleep 2; done

echo "Setup OK. Next: scripts/import-workflows.sh <system-name|all>"
