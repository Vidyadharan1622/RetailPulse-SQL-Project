# RetailPulse — Retail Sales & Inventory Management Database

A portfolio SQL project using MySQL 8 to model retail customers, suppliers, products, inventory, orders, payments and sales reporting.

## Run order
Run these scripts in MySQL Workbench or MySQL CLI, in order:
1. database/01_schema.sql (drops and recreates the retailpulse database)
2. database/02_seed_data.sql
3. database/03_indexes.sql
4. database/04_views.sql
5. database/05_procedures.sql
6. database/06_triggers.sql
7. database/07_analytics.sql

CLI example: mysql -u root -p < database/01_schema.sql

## Features
- Normalized relational schema with PK, FK, UNIQUE and CHECK constraints.
- Customers, suppliers, categories, products, inventory, orders, order items, payments and audit tables.
- Joins, grouping, HAVING, subqueries, CTEs and window functions.
- Views for order summaries, product sales, low stock and customer lifetime value.
- Stored procedures for restocking, placing orders with transaction safety, and customer order history.
- Triggers to prevent negative stock and audit order status changes.
- Workload-oriented indexes and EXPLAIN example.

## Business questions
Top revenue products, monthly revenue, average order value, customer lifetime value, low stock, category rankings, payment success rate and products never ordered.

## Design notes
Order item unit prices are snapshots, preserving historical prices. DECIMAL is used for money. Inventory movements provide an auditable stock ledger. The order placement procedure locks the stock row and rolls back on SQL errors.

## Resume description
**RetailPulse — Retail Sales & Inventory Management Database | MySQL 8**
- Designed a normalized relational database for customers, suppliers, products, inventory, orders and payments using MySQL 8.
- Developed analytical queries using joins, CTEs, subqueries, aggregates and window functions for sales and customer insights.
- Implemented views, stored procedures, triggers, constraints and indexes to support stock automation, data integrity and reporting.

Only claim features as tested after running the scripts yourself. See docs/test-plan.md for validation steps and docs/er-diagram.md for the ER model.