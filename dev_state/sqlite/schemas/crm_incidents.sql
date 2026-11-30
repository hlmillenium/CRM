PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE incidents(id TEXT PRIMARY KEY, title TEXT NOT NULL, status TEXT NOT NULL, cause TEXT, resolution TEXT, evidence TEXT, commit_sha TEXT);
