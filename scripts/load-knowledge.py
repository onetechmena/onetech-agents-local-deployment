#!/usr/bin/env python3
"""Load each agent's knowledge file into its Qdrant collection (RAG).
Stdlib only. Embeds with Ollama (nomic-embed-text), upserts into Qdrant.
Usage: python3 scripts/load-knowledge.py [system-name|all]"""
import json, os, sys, urllib.request, hashlib, re

BASE = os.path.join(os.path.dirname(__file__), '..')
OLLAMA = 'http://localhost:11434'
QDRANT = 'http://localhost:6333'
EMB = 'nomic-embed-text'
CHUNK = 1200

SYSTEMS = ['marketing-agent-system', 'customer-service-agent-system', 'data-analytics-agent-system',
           'design-agent-system', 'content-production-agent-system', 'dev-engineering-agent-system']

def post(url, payload):
    req = urllib.request.Request(url, data=json.dumps(payload).encode(),
                                 headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read())

def embed(text):
    return post(OLLAMA + '/api/embeddings', {'model': EMB, 'prompt': text})['embedding']

target = sys.argv[1] if len(sys.argv) > 1 else 'all'
systems = SYSTEMS if target == 'all' else [target]
total = 0
for sysname in systems:
    kdir = os.path.join(BASE, 'workflows', sysname, 'knowledge')
    if not os.path.isdir(kdir):
        continue
    for fn in sorted(os.listdir(kdir)):
        if not fn.endswith('.knowledge.md'):
            continue
        coll = f"{sysname}__{fn[:-len('.knowledge.md')]}"
        text = open(os.path.join(kdir, fn), encoding='utf-8').read()
        chunks = [text[i:i+CHUNK] for i in range(0, len(text), CHUNK)] or ['']
        points = []
        for c in chunks:
            vec = embed(c)
            pid = int(hashlib.md5((coll + c[:80]).hexdigest()[:12], 16) % (2**31))
            points.append({'id': pid, 'vector': vec, 'payload': {'content': c, 'source': fn}})
        post(QDRANT + f'/collections/{coll}/points?wait=true', {'points': points})
        total += len(points)
        print(f'{coll}: {len(points)} chunks')
print(f'Done. {total} chunks embedded.')
