#!/usr/bin/env bash
# Import OneTech agent workflows into the local n8n container.
# Usage: scripts/import-workflows.sh [system-name|all]   (default: all)
# Expects the six system zips unpacked under ./workflows/<system>/
set -euo pipefail
cd "$(dirname "$0")/.."
TARGET="${1:-all}"

SYSTEMS="marketing-agent-system customer-service-agent-system data-analytics-agent-system design-agent-system content-production-agent-system dev-engineering-agent-system"
[ "$TARGET" = "all" ] || SYSTEMS="$TARGET"

N8N_CID=$(docker compose ps -q n8n)
mkdir -p /tmp/onetech-patch

for sys in $SYSTEMS; do
  [ -d "workflows/$sys/agents" ] || { echo "SKIP $sys (not found under ./workflows/)"; continue; }
  echo "== $sys"
  for f in "workflows/$sys/agents"/*.n8n.json "workflows/$sys/workflow"/*.json; do
    [ -f "$f" ] || continue
    base=$(basename "$f")
    # Patch URLs so containers talk over the docker network (host localhost -> service names)
    sed -e 's#http://localhost:11434#http://ollama:11434#g' \
        -e 's#http://localhost:6333#http://qdrant:6333#g' \
        "$f" > "/tmp/onetech-patch/$base"
    docker cp "/tmp/onetech-patch/$base" "$N8N_CID:/tmp/$base"
    if docker exec "$N8N_CID" n8n import:workflow --input="/tmp/$base" 2>&1 | grep -q 'Successfully'; then
      echo "  imported $base"
    else
      echo "  CHECK $base (see n8n output above)"
    fi
  done
done
echo "Import pass done. Activate workflows in the n8n UI after credentials are set."
