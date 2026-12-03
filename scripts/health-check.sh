#!/usr/bin/env bash
# Quick health check of the local stack.
set -uo pipefail
echo "== n8n";      curl -sf http://localhost:5678/healthz && echo " OK" || echo "DOWN"
echo "== Ollama";   curl -sf http://localhost:11434/api/tags | head -c 400; echo
echo "== Qdrant";   curl -sf http://localhost:6333/collections | head -c 600; echo
