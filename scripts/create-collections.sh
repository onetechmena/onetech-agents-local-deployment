#!/usr/bin/env bash
# Create one Qdrant collection per agent (vector size 768 = nomic-embed-text, cosine).
# Usage: scripts/create-collections.sh
set -euo pipefail
cd "$(dirname "$0")/.."
QDRANT_URL="http://localhost:6333"

SYSTEMS="marketing-agent-system customer-service-agent-system data-analytics-agent-system design-agent-system content-production-agent-system dev-engineering-agent-system"
for sys in $SYSTEMS; do
  [ -d "workflows/$sys/knowledge" ] || continue
  for f in "workflows/$sys/knowledge"/*.knowledge.md; do
    [ -f "$f" ] || continue
    coll="${sys}__$(basename "$f" .knowledge.md)"
    code=$(curl -s -o /dev/null -w '%{http_code}' -X PUT "$QDRANT_URL/collections/$coll" \
      -H 'Content-Type: application/json' \
      -d '{"vectors": {"size": 768, "distance": "Cosine"}}')
    echo "$code $coll"
  done
done
echo "Collections created (existing ones return a 400/409 that is safe to ignore)."
