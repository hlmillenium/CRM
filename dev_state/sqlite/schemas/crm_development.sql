PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE tasks(id TEXT PRIMARY KEY, title TEXT NOT NULL, status TEXT NOT NULL, parent_id TEXT REFERENCES tasks(id), commit_sha TEXT);
