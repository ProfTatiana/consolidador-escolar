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
import re
def tokens(s):
    return re.findall(r"'(?:''|[^'])*'|\x22(?:\x22\x22|[^\x22])*\x22|[A-Za-z_][A-Za-z_0-9]*|[0-9]+(?:\.[0-9]+)?|<=|>=|<>|!=|==|\|\||[^\s]", s)
def canonical(s):
    return tuple(t if t.startswith(("'", '"')) else t.lower() for t in tokens(s.rstrip().rstrip(";")))
root = Path(__file__).resolve().parents[1]
with sqlite3.connect(":memory:") as db:
    db.execute("PRAGMA foreign_keys=ON")
    for path in sorted((root/"migrations").glob("000[1-6]_*.sql")):
        db.executescript(path.read_text(encoding="utf-8"))
    expected = {(t,n):s for t,n,_,s in db.execute(sql)}
missing = expected.keys()-remote.keys()
extra = remote.keys()-expected.keys()
different = [k for k in expected.keys() & remote.keys() if canonical(expected[k]) != canonical(remote[k])]
for label, keys in (("AUSENTE",missing),("EXTRA",extra),("DDL DIVERGENTE",different)):
    for k in sorted(keys): print(label,*k)
print("Objetos esperados:",len(expected),"equivalentes por tokens:",len(expected)-len(missing)-len(different))
if missing or extra or different:
    raise SystemExit("Reconciliacao bloqueada: revisar diferencas.")
print("BASE 0001-0006 conferida por tokens SQL; nenhuma escrita realizada.")
