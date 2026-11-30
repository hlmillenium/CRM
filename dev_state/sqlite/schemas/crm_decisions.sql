PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE decisions(id TEXT PRIMARY KEY, question TEXT NOT NULL, answer TEXT, status TEXT NOT NULL, source TEXT NOT NULL, decided_at TEXT);
