ALTER TABLE payments ADD COLUMN expires_at TIMESTAMPTZ NOT NULL DEFAULT (now() + interval '24 hours');
ALTER TABLE payments ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT now();
CREATE INDEX idx_payments_status_expiry ON payments(status, expires_at);
CREATE INDEX idx_payment_verifications_payment_time ON payment_verifications(payment_id, checked_at);
