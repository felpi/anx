#!/usr/bin/env bash
# Seed content into DynamoDB (incl. panic + crisis tracks) after `make apply`.
# Crisis/panic items are written isFree + NOT paywalled; asserted by the CI safety gate.
set -euo pipefail
ENV="${ENV:-dev}"
TABLE="content-$( [ "$ENV" = "dev" ] && echo dev || echo prod )"

python3 - <<'PY'
import json, os, boto3, sys
ddb = boto3.resource("dynamodb", region_name="us-east-1")
table = ddb.Table(os.environ["ENV_TABLE"])
data = json.load(open("backend/dynamodb/seed.json"))

def put(pk, item):
    item = dict(item); item["PK"] = pk; item.setdefault("status", "published")
    if item.get("isCrisis") or item.get("isPanic"):
        # Safety assertion: crisis/panic must never be paywalled.
        assert not item.get("requiresEntitlement"), "crisis/panic content must be free"
        item["isFree"] = True
        item["requiresEntitlement"] = None
    table.put_item(Item=item)

for t in data["topics"]:
    put(f"topic#{t['id']}", t)
for c in data["courses"]:
    put(f"course#{c['id']}", {k: v for k, v in c.items() if k != "episodes"})
    for e in c.get("episodes", []):
        e["courseId"] = c["id"]
        put(f"episode#{e['id']}", e)
for r in data["crisisResources"]:
    put(f"resource#{r['id']}", r)
print(f"seeded OK into {table.name}")
PY
