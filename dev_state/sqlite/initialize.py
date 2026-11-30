from pathlib import Path
import sqlite3, json, datetime
ROOT = Path(__file__).resolve().parent
for schema in sorted((ROOT/'schemas').glob('crm_*.sql')):
    target = ROOT/(schema.stem+'.sqlite')
    with sqlite3.connect(target) as db:
        db.execute('PRAGMA foreign_keys=ON')
        version = db.execute('PRAGMA user_version').fetchone()[0]
        if version == 0:
            db.executescript('BEGIN;\n'+schema.read_text(encoding='utf-8')+'\nCOMMIT;')
        elif version != 1:
            raise RuntimeError(f'Unsupported schema: {target}')
        if db.execute('PRAGMA integrity_check').fetchone()[0] != 'ok':
            raise RuntimeError(f'Integrity failure: {target}')
commit = '54b87072f50a67fda1d4d676a018033847e16dad'
parts = sorted((ROOT/'inventory'/commit[:8]).glob('part-*.json'))
assert len(parts)==13
rows = [row for part in parts for row in json.loads(part.read_text(encoding='utf-8'))]
assert len(rows)==30827 and len({r[0] for r in rows})==30827
with sqlite3.connect(ROOT/'crm_inventory.sqlite') as db:
    db.execute('PRAGMA foreign_keys=ON')
    db.execute('INSERT OR IGNORE INTO snapshots VALUES (?,?)',(commit,datetime.datetime.now(datetime.timezone.utc).isoformat()))
    db.executemany('INSERT OR IGNORE INTO files VALUES (?,?,?,?,?,?,?)',((commit,*r) for r in rows))
    assert db.execute('SELECT count(*) FROM files WHERE commit_sha=?',(commit,)).fetchone()[0]==30827
    assert not db.execute('PRAGMA foreign_key_check').fetchall()
print('Nine databases initialized; inventory: 30827 entries')
