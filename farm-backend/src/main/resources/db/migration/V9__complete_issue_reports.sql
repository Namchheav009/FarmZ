ALTER TABLE reports ADD COLUMN resolution_note VARCHAR(1000);
ALTER TABLE reports ADD COLUMN resolved_at TIMESTAMPTZ;
ALTER TABLE reports ADD COLUMN resolved_by UUID REFERENCES users(id);
CREATE INDEX idx_reports_status_created ON reports(status, created_at);
