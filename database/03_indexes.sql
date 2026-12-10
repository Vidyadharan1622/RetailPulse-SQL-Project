USE retailpulse;
CREATE INDEX idx_orders_customer_date ON sales_orders(customer_id,order_date);
CREATE INDEX idx_orders_status_date ON sales_orders(status,order_date);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_products_category_active ON products(category_id,is_active);
CREATE INDEX idx_payments_status_date ON payments(payment_status,payment_date);
CREATE INDEX idx_movements_product_date ON inventory_movements(product_id,created_at);
EXPLAIN SELECT order_id,order_date,status FROM sales_orders
WHERE status='DELIVERED' AND order_date>='2025-01-01' AND order_date<'2026-01-01';