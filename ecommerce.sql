-- ecommerce_schema.sql
-- Complete MySQL schema for a simple E-commerce Store
-- Includes: CREATE DATABASE, tables, constraints, and relationships

-- Drop and recreate database
DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce_db;

-- ======================
-- Users & Auth
-- ======================
CREATE TABLE Roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role_id INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES Roles(role_id)
);

-- Seed roles
INSERT INTO Roles (role_name) VALUES ('customer'), ('admin');

-- ======================
-- Customers & Addresses (One-to-Many)
-- ======================
CREATE TABLE Customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL UNIQUE, -- optional link to Users table
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(30),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_customer_user FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  address_line1 VARCHAR(255) NOT NULL,
  address_line2 VARCHAR(255),
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(30),
  country VARCHAR(100) NOT NULL,
  is_billing BOOLEAN DEFAULT FALSE,
  is_shipping BOOLEAN DEFAULT TRUE,
  CONSTRAINT fk_address_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- ======================
-- Suppliers & Categories
-- ======================
CREATE TABLE Suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_name VARCHAR(200) NOT NULL,
  contact_email VARCHAR(255),
  phone VARCHAR(30)
);

CREATE TABLE Categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
);

-- ======================
-- Products & Inventory
-- ======================
CREATE TABLE Products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT,
  sku VARCHAR(100) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  weight DECIMAL(8,2),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_product_supplier FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

CREATE TABLE Inventory (
  product_id INT PRIMARY KEY,
  quantity INT NOT NULL DEFAULT 0,
  restock_date DATE,
  CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Many-to-Many: Products <-> Categories
CREATE TABLE ProductCategories (
  product_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (product_id, category_id),
  CONSTRAINT fk_pc_product FOREIGN KEY (product_id) REFERENCES Products(product_id),
  CONSTRAINT fk_pc_category FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- ======================
-- Orders & OrderItems (One-to-Many & Many-to-Many via junction)
-- ======================
CREATE TABLE Orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  status ENUM('pending','processing','shipped','delivered','cancelled','returned') DEFAULT 'pending',
  shipping_address_id INT,
  billing_address_id INT,
  total_amount DECIMAL(12,2) DEFAULT 0,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
  CONSTRAINT fk_order_ship_addr FOREIGN KEY (shipping_address_id) REFERENCES Addresses(address_id),
  CONSTRAINT fk_order_bill_addr FOREIGN KEY (billing_address_id) REFERENCES Addresses(address_id)
);

CREATE TABLE OrderItems (
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, product_id),
  CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- ======================
-- Payments (One-to-One / One-to-Many depending on gateway)
-- ======================
CREATE TABLE Payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  paid_amount DECIMAL(12,2) NOT NULL,
  method ENUM('card','paypal','bank_transfer','cash') DEFAULT 'card',
  payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  status ENUM('completed','failed','pending','refunded') DEFAULT 'completed',
  transaction_ref VARCHAR(255),
  CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
);

-- ======================
-- Product Reviews (Many customers can review many products)
-- ======================
CREATE TABLE Reviews (
  review_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  customer_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title VARCHAR(255),
  body TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES Products(product_id),
  CONSTRAINT fk_review_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- ======================
-- Product Images (One-to-Many)
-- ======================
CREATE TABLE ProductImages (
  image_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  url VARCHAR(1000) NOT NULL,
  alt_text VARCHAR(255),
  is_primary BOOLEAN DEFAULT FALSE,
  CONSTRAINT fk_image_product FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- ======================
-- Sample Data (small) - optional but helpful for testing
-- ======================
INSERT INTO Suppliers (supplier_name, contact_email) VALUES
  ('Acme Electronics','sales@acme.example'),
  ('Gizmo Supplies','hello@gizmo.example');

INSERT INTO Categories (category_name, description) VALUES
  ('Laptops','Portable computers'),
  ('Peripherals','Keyboards, mice, and accessories'),
  ('Phones','Mobile phones and accessories');

INSERT INTO Products (supplier_id, sku, name, description, price) VALUES
  (1,'ACME-LAP-001','Acme Laptop Pro','14-inch laptop with 8GB RAM',899.00),
  (2,'GIZ-KEY-101','Gizmo Mechanical Keyboard','Compact mechanical keyboard',79.50),
  (1,'ACME-MOB-01','Acme Phone X','5.8-inch smartphone',499.00);

INSERT INTO Inventory (product_id, quantity) VALUES
  (1, 25),(2, 150),(3, 60);

INSERT INTO ProductCategories (product_id, category_id) VALUES
  (1,1),(2,2),(3,3);

-- Create a sample user & customer
INSERT INTO Users (username, email, password_hash, role_id) VALUES
  ('jdoe','jdoe@example.com','$2y$10$examplehash',1);

INSERT INTO Customers (user_id, first_name, last_name, phone) VALUES
  (1,'John','Doe','+254700000000');

-- Insert an address
INSERT INTO Addresses (customer_id, address_line1, city, country, is_billing, is_shipping) VALUES
  (1,'123 Main St','Nairobi','Kenya',TRUE,TRUE);

-- Create a sample order
INSERT INTO Orders (customer_id, shipping_address_id, billing_address_id, total_amount, status) VALUES
  (1,1,1,978.50,'processing');

INSERT INTO OrderItems (order_id, product_id, quantity, unit_price) VALUES
  (1,1,1,899.00),(1,2,1,79.50);

INSERT INTO Payments (order_id, paid_amount, method, transaction_ref) VALUES
  (1,978.50,'card','TXN-EX-0001');

-- ======================
-- Helpful Indexes
-- ======================
CREATE INDEX idx_products_name ON Products(name);
CREATE INDEX idx_orders_customer ON Orders(customer_id);
CREATE INDEX idx_reviews_product ON Reviews(product_id);

-- End of schema
