USE retailpulse;
INSERT INTO categories(category_name,description) VALUES
('Electronics','Consumer electronics'),('Home & Kitchen','Home appliances'),
('Fashion','Clothing and accessories'),('Books','Books and learning materials');
INSERT INTO suppliers(supplier_name,contact_email,city) VALUES
('Nova Distributors','sales@nova.example','Chennai'),
('Prime Wholesale','orders@prime.example','Coimbatore'),
('Metro Supply Co','hello@metro.example','Madurai'),
('Aster Traders','contact@aster.example','Bengaluru');
INSERT INTO customers(first_name,last_name,email,phone,city) VALUES
('Aarav','Kumar','aarav.kumar@example.com','9000000001','Chennai'),
('Diya','Sharma','diya.sharma@example.com','9000000002','Madurai'),
('Arjun','Rao','arjun.rao@example.com','9000000003','Coimbatore'),
('Meera','Iyer','meera.iyer@example.com','9000000004','Chennai'),
('Kavin','Raj','kavin.raj@example.com','9000000005','Trichy'),
('Nila','Devi','nila.devi@example.com','9000000006','Madurai'),
('Rohan','Das','rohan.das@example.com','9000000007','Bengaluru'),
('Ananya','Sen','ananya.sen@example.com','9000000008','Salem');
INSERT INTO products(category_id,supplier_id,sku,product_name,unit_price) VALUES
(1,1,'ELEC-001','Wireless Mouse',599.00),(1,1,'ELEC-002','Mechanical Keyboard',2499.00),
(1,2,'ELEC-003','USB-C Hub',1799.00),(1,4,'ELEC-004','Bluetooth Speaker',3299.00),
(2,2,'HOME-001','Electric Kettle',1299.00),(2,3,'HOME-002','Mixer Grinder',3499.00),
(2,3,'HOME-003','LED Desk Lamp',899.00),(3,4,'FASH-001','Cotton T-Shirt',499.00),
(3,4,'FASH-002','Travel Backpack',1599.00),(4,2,'BOOK-001','SQL Fundamentals',699.00),
(4,1,'BOOK-002','Database Design Guide',849.00),(3,3,'FASH-003','Running Shoes',2799.00);
INSERT INTO inventory(product_id,quantity_on_hand,reorder_level) VALUES
(1,80,15),(2,35,8),(3,42,10),(4,18,6),(5,55,12),(6,20,7),
(7,9,10),(8,100,20),(9,25,8),(10,60,12),(11,7,10),(12,30,9);
INSERT INTO inventory_movements(product_id,movement_type,quantity_change,movement_note)
SELECT product_id,'OPENING',quantity_on_hand,'Initial sample stock' FROM inventory;
INSERT INTO sales_orders(customer_id,order_date,status,notes) VALUES
(1,'2025-01-05 10:15:00','DELIVERED','Website order'),
(2,'2025-01-12 14:20:00','DELIVERED','Store pickup'),
(3,'2025-02-03 09:30:00','DELIVERED','Website order'),
(4,'2025-02-18 16:10:00','SHIPPED','Priority delivery'),
(5,'2025-03-02 11:00:00','DELIVERED','Website order'),
(1,'2025-03-15 12:45:00','DELIVERED','Repeat customer'),
(6,'2025-04-07 13:05:00','CONFIRMED','UPI pending'),
(7,'2025-04-21 17:30:00','DELIVERED','Website order'),
(8,'2025-05-09 10:00:00','CANCELLED','Customer cancelled'),
(2,'2025-05-22 15:25:00','DELIVERED','Repeat customer');
INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES
(1,1,2,599.00),(1,10,1,699.00),(2,5,1,1299.00),(2,8,2,499.00),
(3,2,1,2499.00),(3,3,1,1799.00),(4,6,1,3499.00),(4,7,2,899.00),
(5,9,1,1599.00),(5,11,1,849.00),(6,4,1,3299.00),(6,1,1,599.00),
(7,12,1,2799.00),(7,8,1,499.00),(8,3,2,1799.00),(8,10,2,699.00),
(9,5,1,1299.00),(10,2,1,2499.00),(10,9,1,1599.00);
INSERT INTO payments(order_id,amount,payment_method,payment_status,transaction_reference) VALUES
(1,1897.00,'UPI','SUCCESS','RP-TXN-1001'),(2,2297.00,'CARD','SUCCESS','RP-TXN-1002'),
(3,4298.00,'UPI','SUCCESS','RP-TXN-1003'),(4,5297.00,'NET_BANKING','SUCCESS','RP-TXN-1004'),
(5,2448.00,'CARD','SUCCESS','RP-TXN-1005'),(6,3898.00,'UPI','SUCCESS','RP-TXN-1006'),
(7,3298.00,'UPI','PENDING','RP-TXN-1007'),(8,4996.00,'CARD','SUCCESS','RP-TXN-1008'),
(9,1299.00,'CASH','REFUNDED','RP-TXN-1009'),(10,4098.00,'UPI','SUCCESS','RP-TXN-1010');
-- Adjust available stock for sample orders that are not cancelled.
UPDATE inventory i JOIN (
 SELECT oi.product_id,SUM(oi.quantity) sold_qty FROM order_items oi
 JOIN sales_orders so ON so.order_id=oi.order_id
 WHERE so.status IN('CONFIRMED','SHIPPED','DELIVERED') GROUP BY oi.product_id
) s ON s.product_id=i.product_id
SET i.quantity_on_hand=GREATEST(i.quantity_on_hand-s.sold_qty,0);
INSERT INTO inventory_movements(product_id,order_id,movement_type,quantity_change,movement_note)
SELECT oi.product_id,oi.order_id,'SALE',-oi.quantity,'Historical sample order'
FROM order_items oi JOIN sales_orders so ON so.order_id=oi.order_id
WHERE so.status IN('CONFIRMED','SHIPPED','DELIVERED');