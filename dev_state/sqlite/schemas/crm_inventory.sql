PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE snapshots(commit_sha TEXT PRIMARY KEY, captured_at TEXT NOT NULL); CREATE TABLE files(commit_sha TEXT NOT NULL REFERENCES snapshots(commit_sha), path TEXT NOT NULL, kind TEXT NOT NULL, mode TEXT NOT NULL, sha TEXT NOT NULL, size INTEGER, excluded INTEGER NOT NULL CHECK(excluded IN (0,1)), PRIMARY KEY(commit_sha,path)); CREATE INDEX files_sha ON files(sha);
