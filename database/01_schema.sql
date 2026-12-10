-- MySQL 8.0+ | WARNING: drops and recreates retailpulse.
DROP DATABASE IF EXISTS retailpulse;
CREATE DATABASE retailpulse CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE retailpulse;

CREATE TABLE customers (
 customer_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 first_name VARCHAR(60) NOT NULL, last_name VARCHAR(60) NOT NULL,
 email VARCHAR(150) NOT NULL UNIQUE, phone VARCHAR(25), city VARCHAR(80) NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE suppliers (
 supplier_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 supplier_name VARCHAR(120) NOT NULL, contact_email VARCHAR(150) UNIQUE,
 city VARCHAR(80) NOT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categories (
 category_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 category_name VARCHAR(80) NOT NULL UNIQUE, description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE products (
 product_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 category_id BIGINT UNSIGNED NOT NULL, supplier_id BIGINT UNSIGNED NOT NULL,
 sku VARCHAR(40) NOT NULL UNIQUE, product_name VARCHAR(140) NOT NULL,
 unit_price DECIMAL(12,2) NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT chk_product_price CHECK(unit_price >= 0),
 CONSTRAINT fk_product_category FOREIGN KEY(category_id) REFERENCES categories(category_id),
 CONSTRAINT fk_product_supplier FOREIGN KEY(supplier_id) REFERENCES suppliers(supplier_id)
) ENGINE=InnoDB;

CREATE TABLE inventory (
 product_id BIGINT UNSIGNED PRIMARY KEY, quantity_on_hand INT NOT NULL DEFAULT 0,
 reorder_level INT NOT NULL DEFAULT 5,
 last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT chk_inventory_qty CHECK(quantity_on_hand >= 0),
 CONSTRAINT chk_reorder_level CHECK(reorder_level >= 0),
 CONSTRAINT fk_inventory_product FOREIGN KEY(product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE sales_orders (
 order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, customer_id BIGINT UNSIGNED NOT NULL,
 order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status ENUM('PENDING','CONFIRMED','SHIPPED','DELIVERED','CANCELLED') NOT NULL DEFAULT 'PENDING',
 notes VARCHAR(500), CONSTRAINT fk_order_customer FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
 order_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 order_id BIGINT UNSIGNED NOT NULL, product_id BIGINT UNSIGNED NOT NULL,
 quantity INT NOT NULL, unit_price DECIMAL(12,2) NOT NULL,
 CONSTRAINT chk_item_quantity CHECK(quantity > 0),
 CONSTRAINT chk_item_price CHECK(unit_price >= 0),
 CONSTRAINT uq_order_product UNIQUE(order_id,product_id),
 CONSTRAINT fk_item_order FOREIGN KEY(order_id) REFERENCES sales_orders(order_id) ON DELETE CASCADE,
 CONSTRAINT fk_item_product FOREIGN KEY(product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
 payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, order_id BIGINT UNSIGNED NOT NULL,
 payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, amount DECIMAL(12,2) NOT NULL,
 payment_method ENUM('CASH','CARD','UPI','NET_BANKING') NOT NULL,
 payment_status ENUM('PENDING','SUCCESS','FAILED','REFUNDED') NOT NULL DEFAULT 'PENDING',
 transaction_reference VARCHAR(100) UNIQUE,
 CONSTRAINT chk_payment_amount CHECK(amount > 0),
 CONSTRAINT fk_payment_order FOREIGN KEY(order_id) REFERENCES sales_orders(order_id)
) ENGINE=InnoDB;

CREATE TABLE inventory_movements (
 movement_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, product_id BIGINT UNSIGNED NOT NULL,
 order_id BIGINT UNSIGNED NULL,
 movement_type ENUM('OPENING','SALE','RESTOCK','ADJUSTMENT','RETURN') NOT NULL,
 quantity_change INT NOT NULL, movement_note VARCHAR(255),
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_movement_product FOREIGN KEY(product_id) REFERENCES products(product_id),
 CONSTRAINT fk_movement_order FOREIGN KEY(order_id) REFERENCES sales_orders(order_id)
) ENGINE=InnoDB;

CREATE TABLE order_status_history (
 history_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, order_id BIGINT UNSIGNED NOT NULL,
 old_status VARCHAR(20), new_status VARCHAR(20) NOT NULL,
 changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_history_order FOREIGN KEY(order_id) REFERENCES sales_orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;