PRAGMA foreign_keys=ON;
PRAGMA user_version=1;
CREATE TABLE cases(id TEXT PRIMARY KEY, title TEXT NOT NULL, requirement TEXT); CREATE TABLE runs(id TEXT PRIMARY KEY, commit_sha TEXT NOT NULL, environment TEXT NOT NULL, started_at TEXT NOT NULL); CREATE TABLE results(id TEXT PRIMARY KEY, run_id TEXT NOT NULL REFERENCES runs(id), case_id TEXT NOT NULL REFERENCES cases(id), status TEXT NOT NULL CHECK(status IN ('PENDING','RUNNING','PASS','FAIL','BLOCKED','RETEST','SKIPPED')), evidence TEXT, CHECK(status NOT IN ('PASS','FAIL') OR (evidence IS NOT NULL AND length(trim(evidence))>0)));
