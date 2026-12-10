USE retailpulse;
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT so.order_id,so.order_date,so.status,c.customer_id,
 CONCAT(c.first_name,' ',c.last_name) customer_name,
 COALESCE(SUM(oi.quantity*oi.unit_price),0) order_total,
 COUNT(oi.order_item_id) line_count
FROM sales_orders so JOIN customers c ON c.customer_id=so.customer_id
LEFT JOIN order_items oi ON oi.order_id=so.order_id
GROUP BY so.order_id,so.order_date,so.status,c.customer_id,c.first_name,c.last_name;

CREATE OR REPLACE VIEW vw_product_sales AS
SELECT p.product_id,p.sku,p.product_name,cat.category_name,
 COALESCE(SUM(CASE WHEN so.status<>'CANCELLED' THEN oi.quantity ELSE 0 END),0) units_sold,
 COALESCE(SUM(CASE WHEN so.status<>'CANCELLED' THEN oi.quantity*oi.unit_price ELSE 0 END),0) sales_revenue
FROM products p JOIN categories cat ON cat.category_id=p.category_id
LEFT JOIN order_items oi ON oi.product_id=p.product_id
LEFT JOIN sales_orders so ON so.order_id=oi.order_id
GROUP BY p.product_id,p.sku,p.product_name,cat.category_name;

CREATE OR REPLACE VIEW vw_low_stock AS
SELECT p.product_id,p.sku,p.product_name,i.quantity_on_hand,i.reorder_level,
 (i.reorder_level-i.quantity_on_hand) units_below_reorder
FROM products p JOIN inventory i ON i.product_id=p.product_id
WHERE i.quantity_on_hand<=i.reorder_level;

CREATE OR REPLACE VIEW vw_customer_lifetime_value AS
SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name,c.email,
 COUNT(DISTINCT CASE WHEN so.status<>'CANCELLED' THEN so.order_id END) order_count,
 COALESCE(SUM(CASE WHEN so.status<>'CANCELLED' THEN oi.quantity*oi.unit_price ELSE 0 END),0) lifetime_value
FROM customers c LEFT JOIN sales_orders so ON so.customer_id=c.customer_id
LEFT JOIN order_items oi ON oi.order_id=so.order_id
GROUP BY c.customer_id,c.first_name,c.last_name,c.email;