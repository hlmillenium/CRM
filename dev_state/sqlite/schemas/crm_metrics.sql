PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE measurements(id TEXT PRIMARY KEY, metric TEXT NOT NULL, value REAL NOT NULL, unit TEXT NOT NULL, measured_at TEXT NOT NULL, source TEXT NOT NULL);
