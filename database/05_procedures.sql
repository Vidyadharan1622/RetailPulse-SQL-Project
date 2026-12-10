USE retailpulse;
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_restock_product$$
CREATE PROCEDURE sp_restock_product(IN p_product_id BIGINT UNSIGNED,IN p_quantity INT,IN p_note VARCHAR(255))
BEGIN
 DECLARE v_exists INT DEFAULT 0;
 IF p_quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Restock quantity must be positive'; END IF;
 SELECT COUNT(*) INTO v_exists FROM inventory WHERE product_id=p_product_id;
 IF v_exists=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Inventory record not found'; END IF;
 START TRANSACTION;
 UPDATE inventory SET quantity_on_hand=quantity_on_hand+p_quantity WHERE product_id=p_product_id;
 INSERT INTO inventory_movements(product_id,movement_type,quantity_change,movement_note)
 VALUES(p_product_id,'RESTOCK',p_quantity,COALESCE(p_note,'Manual restock'));
 COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_place_order$$
CREATE PROCEDURE sp_place_order(IN p_customer_id BIGINT UNSIGNED,IN p_product_id BIGINT UNSIGNED,
 IN p_quantity INT,OUT p_order_id BIGINT UNSIGNED)
BEGIN
 DECLARE v_price DECIMAL(12,2);
 DECLARE v_stock INT;
 DECLARE v_customer_count INT DEFAULT 0;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 IF p_quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Order quantity must be positive'; END IF;
 SELECT COUNT(*) INTO v_customer_count FROM customers WHERE customer_id=p_customer_id;
 IF v_customer_count=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Customer does not exist'; END IF;
 START TRANSACTION;
 SELECT p.unit_price,i.quantity_on_hand INTO v_price,v_stock
 FROM products p JOIN inventory i ON i.product_id=p.product_id
 WHERE p.product_id=p_product_id AND p.is_active=TRUE FOR UPDATE;
 IF v_stock IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Active product or inventory not found'; END IF;
 IF v_stock<p_quantity THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Insufficient stock'; END IF;
 INSERT INTO sales_orders(customer_id,status,notes) VALUES(p_customer_id,'CONFIRMED','Created by sp_place_order');
 SET p_order_id=LAST_INSERT_ID();
 INSERT INTO order_items(order_id,product_id,quantity,unit_price) VALUES(p_order_id,p_product_id,p_quantity,v_price);
 UPDATE inventory SET quantity_on_hand=quantity_on_hand-p_quantity WHERE product_id=p_product_id;
 INSERT INTO inventory_movements(product_id,order_id,movement_type,quantity_change,movement_note)
 VALUES(p_product_id,p_order_id,'SALE',-p_quantity,'Stored procedure order');
 COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_customer_order_history$$
CREATE PROCEDURE sp_customer_order_history(IN p_customer_id BIGINT UNSIGNED)
BEGIN
 SELECT order_id,order_date,status,order_total FROM vw_order_summary
 WHERE customer_id=p_customer_id ORDER BY order_date DESC;
END$$
DELIMITER ;

-- Example: CALL sp_restock_product(7,10,'Restock test');
-- SET @order_id=0; CALL sp_place_order(1,1,2,@order_id); SELECT @order_id;
-- CALL sp_customer_order_history(1);