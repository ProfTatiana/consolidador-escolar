import os, json, sqlite3, urllib.request, urllib.error, hashlib
from pathlib import Path
import re
def tokens(s):
    return re.findall(r"'(?:''|[^'])*'|\x22(?:\x22\x22|[^\x22])*\x22|[A-Za-z_][A-Za-z_0-9]*|[0-9]+(?:\.[0-9]+)?|<=|>=|<>|!=|==|\|\||[^\s]", s)
def canonical(s):
    return tuple(t if t.startswith(("'", '"')) else t.lower() for t in tokens(s.rstrip().rstrip(";")))

root = Path(__file__).resolve().parents[1]
account = os.environ["CLOUDFLARE_ACCOUNT_ID"]
token = os.environ["CLOUDFLARE_API_TOKEN"]
url = f"https://api.cloudflare.com/client/v4/accounts/{account}/d1/database/bd131046-722c-41a9-b5b6-354694c8b770/query"
def query(sql, params=None):
    body = {"sql":sql}
    if params is not None: body["params"] = params
    req = urllib.request.Request(url, data=json.dumps(body).encode(), headers={"Authorization":f"Bearer {token}","Content-Type":"application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req,timeout=60) as response: p=json.load(response)
    except urllib.error.HTTPError as e:
        raise SystemExit(f"Cloudflare HTTP {e.code}; interrompido, nao repetir sem conferir inventario.")
    if not p.get("success") or not p.get("result") or not all(x.get("success") for x in p["result"]):
        raise SystemExit("Operacao nao confirmada; conferir inventario.")
    return p["result"][0].get("results",[])
sql = "SELECT type,name,sql FROM sqlite_master WHERE type IN ('table','index','trigger','view') AND sql IS NOT NULL AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' ORDER BY type,name"
def remote():
    return {(r["type"],r["name"]):canonical(r["sql"]) for r in query(sql)}
def local(db):
    return {(t,n):canonical(s) for t,n,s in db.execute(sql)}
paths = sorted((root/"migrations").glob("000[1-7]_*.sql"))
assert len(paths)==7
ledger = "CREATE TABLE historico_migracoes_app (nome TEXT PRIMARY KEY NOT NULL, sha256 TEXT NOT NULL, modo TEXT NOT NULL CHECK(modo IN ('reconciliada','aplicada')), registrado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
with sqlite3.connect(":memory:") as db:
    db.execute("PRAGMA foreign_keys=ON")
    for p in paths[:6]: db.executescript(p.read_text(encoding="utf-8"))
    base=local(db)
    db.execute(ledger)
    baseline=local(db)
    migration=paths[6].read_text(encoding="utf-8")
    db.executescript(migration)
    final=local(db)
    assert not db.execute("PRAGMA foreign_key_check").fetchall()
def check_history(count):
    rows=query("SELECT nome,sha256,modo FROM historico_migracoes_app ORDER BY nome")
    expected=[{"nome":p.name,"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"modo":"reconciliada" if i<6 else "aplicada"} for i,p in enumerate(paths[:count])]
    if rows!=expected: raise SystemExit("Historico divergente; revisao manual obrigatoria.")
def record(p,mode):
    query("INSERT INTO historico_migracoes_app(nome,sha256,modo) VALUES(?,?,?)",[p.name,hashlib.sha256(p.read_bytes()).hexdigest(),mode])
state=remote()
if state==final:
    check_history(7)
    print("0007 ja aplicada e conferida.")
    raise SystemExit(0)
if state!=base:
    raise SystemExit("Estrutura nao corresponde exatamente a base original; nenhuma escrita iniciada.")
print("Base 0001-0006 conferida novamente.")
# Obtain recovery point before the first write; fail closed.
req = urllib.request.Request(url.rsplit("/",1)[0]+"/time_travel/bookmark", headers={"Authorization":f"Bearer {token}"})
try:
    with urllib.request.urlopen(req,timeout=30) as response:
        recovery=json.load(response)
except (urllib.error.URLError, ValueError):
    raise SystemExit("Ponto de recuperacao indisponivel; nenhuma escrita iniciada.")
bookmark=(recovery.get("result") or {}).get("bookmark")
if not recovery.get("success") or not isinstance(bookmark,str) or not bookmark.strip():
    raise SystemExit("Bookmark nao confirmado; nenhuma escrita iniciada.")
from datetime import datetime, timezone
print("Ponto de recuperacao anterior a migracao:",bookmark,datetime.now(timezone.utc).isoformat(),flush=True)
# Recheck schema after obtaining recovery point.
if remote()!=base:
    raise SystemExit("Estrutura alterada durante preflight; nenhuma escrita iniciada.")
query(ledger)
for p in paths[:6]: record(p,"reconciliada")
if remote()!=baseline: raise SystemExit("Base registrada divergente.")
check_history(6)
query(migration)
if remote()!=final: raise SystemExit("Esquema final divergente; interrompido.")
record(paths[6],"aplicada")
check_history(7)
print("0007 aplicada e conferida; 35 tabelas incluindo historico tecnico.")
