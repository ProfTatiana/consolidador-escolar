import sqlite3
from pathlib import Path

root = Path(__file__).resolve().parents[1]
with sqlite3.connect(":memory:") as db:
    db.execute("PRAGMA foreign_keys=ON")
    for path in sorted((root / "migrations").glob("*.sql")):
        db.executescript(path.read_text(encoding="utf-8"))
        assert not db.execute("PRAGMA foreign_key_check").fetchall(), path.name
        print("OK:", path.name)
    assert db.execute("PRAGMA integrity_check").fetchone() == ("ok",)
    print("Tabelas:", db.execute("SELECT count(*) FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'").fetchone()[0])
