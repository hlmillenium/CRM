PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE releases(id TEXT PRIMARY KEY, version TEXT NOT NULL, commit_sha TEXT NOT NULL, status TEXT NOT NULL, artifact_sha256 TEXT, evidence TEXT);
