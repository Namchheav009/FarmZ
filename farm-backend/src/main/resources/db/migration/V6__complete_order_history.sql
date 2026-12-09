ALTER TABLE order_status_history ADD COLUMN previous_status VARCHAR(30);
ALTER TABLE order_status_history ADD COLUMN reason VARCHAR(500);
CREATE INDEX idx_order_status_history_order_time ON order_status_history(order_id, created_at);
