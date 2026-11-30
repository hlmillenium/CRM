PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE notes(id TEXT PRIMARY KEY, path TEXT NOT NULL, blob_sha TEXT NOT NULL, summary TEXT NOT NULL, reviewed_at TEXT NOT NULL); CREATE TABLE dependencies(id TEXT PRIMARY KEY, source_path TEXT NOT NULL, target_path TEXT NOT NULL, evidence TEXT NOT NULL);
