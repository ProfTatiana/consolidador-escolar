import json
import os
import urllib.request
import urllib.error
import sqlite3
from pathlib import Path

account = os.environ.get("CLOUDFLARE_ACCOUNT_ID")
token = os.environ.get("CLOUDFLARE_API_TOKEN")
if not account or not token:
    raise SystemExit("Configure os dois secrets antes de executar.")
database = "bd131046-722c-41a9-b5b6-354694c8b770"
sql = "SELECT type,name,tbl_name,sql FROM sqlite_master WHERE type IN ('table','index','trigger','view') AND sql IS NOT NULL AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' ORDER BY type,name"
req = urllib.request.Request(
    f"https://api.cloudflare.com/client/v4/accounts/{account}/d1/database/{database}/query",
    data=json.dumps({"sql": sql}).encode(),
    headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
    method="POST",
)
try:
    with urllib.request.urlopen(req, timeout=30) as response:
        payload = json.load(response)
except urllib.error.HTTPError as exc:
    raise SystemExit(f"Cloudflare HTTP {exc.code}; confira permissao e conta.")
if not payload.get("success") or not payload["result"][0].get("success"):
    raise SystemExit("Consulta remota nao confirmada.")
remote = {(r["type"],r["name"]):r["sql"] for r in payload["result"][0]["results"]}
root = Path(__file__).resolve().parents[1]
with sqlite3.connect(":memory:") as db:
    db.execute("PRAGMA foreign_keys=ON")
    previous = set()
    for path in sorted((root/"migrations").glob("*.sql")):
        db.executescript(path.read_text(encoding="utf-8"))
        current = {(t,n):s for t,n,_,s in db.execute(sql)}
        added = set(current)-previous
        missing = added-remote.keys()
        print(path.name, "objetos presentes:", len(added)-len(missing), "/",len(added))
        for t,n in sorted(missing):
            print("  AUSENTE:",t,n)
        previous = set(current)
    for t,n in sorted(set(remote)-set(current)):
        print("EXTRA:",t,n)
    for key in sorted(set(remote)&set(current)):
        if remote[key] != current[key]:
            print("DDL textual diferente (revisar, pode ser formatacao):",*key)
print("Inventario apenas; nenhuma migracao registrada ou aplicada.")
