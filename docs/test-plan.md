# RetailPulse SQL Test Plan

Run after setup scripts against a disposable MySQL 8 database.

| ID | Test | Expected result |
|---|---|---|
| T01 | Count rows in master tables | Sample data appears |
| T02 | Query vw_order_summary | One row per order and calculated total |
| T03 | Query vw_low_stock | Products at/below reorder threshold |
| T04 | Run monthly revenue query | Monthly grouped results |
| T05 | Run category ranking query | Rank restarts per category |
| T06 | CALL sp_restock_product(7,10,'Test') | Stock increases and movement is logged |
| T07 | CALL sp_place_order(1,1,2,@id) | Order created and stock decreases |
| T08 | Place order above available stock | Error raised and transaction rolled back |
| T09 | Update inventory to negative quantity | Trigger rejects update |
| T10 | Change order status | Audit row inserted |
| T11 | Run EXPLAIN on indexed filter | Optimizer shows access plan |
| T12 | Insert duplicate customer email | Unique constraint rejects duplicate |

Verification queries:
~~~sql
USE retailpulse;
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM sales_orders;
SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;
SELECT * FROM inventory_movements ORDER BY movement_id DESC;
SELECT * FROM order_status_history ORDER BY history_id DESC;
~~~

Run each procedure test individually. Check inventory before and after. Test negative stock and insufficient stock using disposable data. Record your actual MySQL version with SELECT VERSION().