USE retailpulse;
DELIMITER $$
DROP TRIGGER IF EXISTS trg_inventory_no_negative_update$$
CREATE TRIGGER trg_inventory_no_negative_update BEFORE UPDATE ON inventory
FOR EACH ROW
BEGIN
 IF NEW.quantity_on_hand<0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Inventory cannot become negative';
 END IF;
END$$

DROP TRIGGER IF EXISTS trg_order_status_audit$$
CREATE TRIGGER trg_order_status_audit AFTER UPDATE ON sales_orders
FOR EACH ROW
BEGIN
 IF OLD.status<>NEW.status THEN
  INSERT INTO order_status_history(order_id,old_status,new_status)
  VALUES(NEW.order_id,OLD.status,NEW.status);
 END IF;
END$$
DELIMITER ;

-- Example: UPDATE sales_orders SET status='SHIPPED' WHERE order_id=1;
-- SELECT * FROM order_status_history WHERE order_id=1;