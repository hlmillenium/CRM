PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE reviews(id TEXT PRIMARY KEY, path TEXT NOT NULL, blob_sha TEXT NOT NULL, status TEXT NOT NULL, findings TEXT, reviewed_at TEXT NOT NULL);
