USE retailpulse;
-- 1. Monthly revenue excluding cancelled orders.
SELECT DATE_FORMAT(so.order_date,'%Y-%m') sales_month,
 SUM(oi.quantity*oi.unit_price) revenue,COUNT(DISTINCT so.order_id) order_count
FROM sales_orders so JOIN order_items oi ON oi.order_id=so.order_id
WHERE so.status<>'CANCELLED'
GROUP BY DATE_FORMAT(so.order_date,'%Y-%m') ORDER BY sales_month;

-- 2. Top five products.
SELECT product_name,units_sold,sales_revenue FROM vw_product_sales ORDER BY sales_revenue DESC LIMIT 5;

-- 3. Customers spending above average (CTE + scalar subquery).
WITH customer_spend AS (
 SELECT c.customer_id,CONCAT(c.first_name,' ',c.last_name) customer_name,
 COALESCE(SUM(CASE WHEN so.status<>'CANCELLED' THEN oi.quantity*oi.unit_price ELSE 0 END),0) spend
 FROM customers c LEFT JOIN sales_orders so ON so.customer_id=c.customer_id
 LEFT JOIN order_items oi ON oi.order_id=so.order_id
 GROUP BY c.customer_id,c.first_name,c.last_name
)
SELECT * FROM customer_spend WHERE spend>(SELECT AVG(spend) FROM customer_spend) ORDER BY spend DESC;

-- 4. Rank products inside each category (window function).
SELECT category_name,product_name,sales_revenue,
 DENSE_RANK() OVER(PARTITION BY category_name ORDER BY sales_revenue DESC) category_rank
FROM vw_product_sales;

-- 5. Reorder alerts.
SELECT * FROM vw_low_stock ORDER BY units_below_reorder DESC;

-- 6. Average order value for delivered orders.
SELECT ROUND(AVG(order_total),2) average_order_value FROM vw_order_summary WHERE status='DELIVERED';

-- 7. Payment success rate.
SELECT COUNT(*) payment_attempts,SUM(payment_status='SUCCESS') successful_payments,
 ROUND(100*SUM(payment_status='SUCCESS')/NULLIF(COUNT(*),0),2) success_rate_pct FROM payments;

-- 8. Products never ordered.
SELECT p.product_id,p.product_name FROM products p
LEFT JOIN order_items oi ON oi.product_id=p.product_id WHERE oi.product_id IS NULL;

-- 9. Supplier stock valuation.
SELECT s.supplier_name,SUM(i.quantity_on_hand*p.unit_price) stock_value
FROM suppliers s JOIN products p ON p.supplier_id=s.supplier_id
JOIN inventory i ON i.product_id=p.product_id GROUP BY s.supplier_id,s.supplier_name ORDER BY stock_value DESC;

-- 10. Running monthly revenue.
WITH monthly_sales AS (
 SELECT DATE_FORMAT(so.order_date,'%Y-%m') sales_month,SUM(oi.quantity*oi.unit_price) revenue
 FROM sales_orders so JOIN order_items oi ON oi.order_id=so.order_id
 WHERE so.status<>'CANCELLED' GROUP BY DATE_FORMAT(so.order_date,'%Y-%m')
)
SELECT sales_month,revenue,SUM(revenue) OVER(ORDER BY sales_month) running_revenue
FROM monthly_sales ORDER BY sales_month;

-- 11. Orders with multiple distinct products.
SELECT order_id,COUNT(DISTINCT product_id) distinct_products
FROM order_items GROUP BY order_id HAVING COUNT(DISTINCT product_id)>1;

-- 12. Customer segmentation.
SELECT customer_id,customer_name,order_count,lifetime_value,
 CASE WHEN order_count>=3 THEN 'LOYAL' WHEN order_count=2 THEN 'REPEAT'
 WHEN order_count=1 THEN 'NEW' ELSE 'NO ORDERS' END customer_segment
FROM vw_customer_lifetime_value ORDER BY lifetime_value DESC;