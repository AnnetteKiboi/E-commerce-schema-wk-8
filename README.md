# 📦 E-commerce Database Schema

## 📖 Overview
This project defines a **relational database schema** for an E-commerce Store using MySQL. The schema models customers, products, orders, payments, categories, and relationships between them. It demonstrates proper use of **normalization, constraints, and relationships**.

---

## ⚙️ Features
- **Well-structured tables** with appropriate data types
- **Primary Keys** and **Foreign Keys** for relationships
- **One-to-Many** and **Many-to-Many** relationships
- **Constraints**: `NOT NULL`, `UNIQUE`, `AUTO_INCREMENT`
- Modular design for scalability (easy to extend with reviews, shipping, etc.)

---

## 🗂️ Schema Structure

### 1. Customers
Stores customer details.
- `customer_id` (PK)
- `first_name`, `last_name`
- `email` (unique)
- `phone`, `address`

### 2. Categories
Defines product categories.
- `category_id` (PK)
- `category_name`

### 3. Products
Stores product details.
- `product_id` (PK)
- `product_name`
- `description`
- `price`
- `stock_quantity`
- `category_id` (FK → Categories)

### 4. Orders
Tracks customer orders.
- `order_id` (PK)
- `customer_id` (FK → Customers)
- `order_date`
- `status`

### 5. Order_Items
Junction table for orders and products.
- `order_id` (FK → Orders)
- `product_id` (FK → Products)
- `quantity`
- `price`

### 6. Payments
Tracks order payments.
- `payment_id` (PK)
- `order_id` (FK → Orders)
- `amount`
- `payment_date`
- `payment_method`

---

## 🔗 Relationships
- **One-to-Many**: A customer can place many orders.
- **Many-to-Many**: Orders and products are linked via `Order_Items`.
- **One-to-Many**: Categories can contain many products.

---

## 🚀 Getting Started

### 1. Run the Schema
Save the SQL file as `ecommerce_schema.sql` and run it:
```bash
mysql -u root -p < ecommerce_schema.sql
```

Or inside MySQL:
```sql
SOURCE /path/to/ecommerce_schema.sql;
```

### 2. Verify
```sql
SHOW DATABASES;
USE ecommerce_db;
SHOW TABLES;
```

---

## 🧪 Testing Queries
Some example queries to test:

- List all customers:
```sql
SELECT * FROM Customers;
```

- Get all products in stock:
```sql
SELECT product_name, stock_quantity FROM Products WHERE stock_quantity > 0;
```

- Retrieve all orders with customer names:
```sql
SELECT o.order_id, o.order_date, c.first_name, c.last_name
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id;
```

---

## 📊 Sample Data Inserts
After creating the schema, you can insert this sample data to test queries:

```sql
-- Insert Customers
INSERT INTO Customers (first_name, last_name, email, phone, address) VALUES
('John', 'Doe', 'john.doe@example.com', '0712345678', 'Nairobi, Kenya'),
('Jane', 'Smith', 'jane.smith@example.com', '0723456789', 'Mombasa, Kenya'),
('Michael', 'Brown', 'michael.brown@example.com', '0734567890', 'Kisumu, Kenya');

-- Insert Categories
INSERT INTO Categories (category_name) VALUES
('Electronics'),
('Clothing'),
('Books');

-- Insert Products
INSERT INTO Products (product_name, description, price, stock_quantity, category_id) VALUES
('Laptop', 'High performance laptop', 85000, 10, 1),
('Headphones', 'Noise-cancelling headphones', 12000, 25, 1),
('T-shirt', 'Cotton T-shirt', 1500, 50, 2),
('Novel', 'Best-selling fiction novel', 2000, 30, 3);

-- Insert Orders
INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, '2025-09-01', 'Shipped'),
(2, '2025-09-02', 'Pending');

-- Insert Order Items
INSERT INTO Order_Items (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 85000),
(1, 2, 2, 12000),
(2, 3, 3, 1500);

-- Insert Payments
INSERT INTO Payments (order_id, amount, payment_date, payment_method) VALUES
(1, 109000, '2025-09-01', 'Credit Card'),
(2, 4500, '2025-09-02', 'Cash');
```

---

## 🔍 Example JOIN Queries

- **Get full order details with customer name and payment info:**
```sql
SELECT o.order_id, o.order_date, o.status, 
       c.first_name, c.last_name, 
       p.amount, p.payment_method
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
LEFT JOIN Payments p ON o.order_id = p.order_id;
```

- **Get all products ordered with quantities per order:**
```sql
SELECT oi.order_id, pr.product_name, oi.quantity, oi.price
FROM Order_Items oi
JOIN Products pr ON oi.product_id = pr.product_id
ORDER BY oi.order_id;
```

- **Get total sales per product:**
```sql
SELECT pr.product_name, SUM(oi.quantity * oi.price) AS total_sales
FROM Order_Items oi
JOIN Products pr ON oi.product_id = pr.product_id
GROUP BY pr.product_name;
```

- **Get all customers and how many orders they have placed:**
```sql
SELECT c.first_name, c.last_name, COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

---

## 📌 Deliverables
This schema demonstrates:
- Use of **1NF, 2NF, 3NF normalization**
- Clear relationships and constraints
- A ready-to-use **E-commerce database foundation** with **sample data and test queries**

---

## 👩‍💻 Author
Designed by **Annette Wanjiku Kiboi** as part of a database management system assignment.
