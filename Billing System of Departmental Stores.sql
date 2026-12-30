-- ==========================================
-- PROJECT 5: BILLING SYSTEM FOR A DEPARTMENTAL STORE
-- Database: departmental_store_db
-- ==========================================

DROP DATABASE IF EXISTS departmental_store_db;

CREATE DATABASE departmental_store_db;

USE departmental_store_db;


-- 1. CUSTOMERS TABLE

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100)
);

INSERT INTO customers (customer_name, phone, email) VALUES
('Rahul', '9876543210', 'rahul@gmail.com'),
('Priya', '9876543211', 'priya@gmail.com'),
('Kiran', '9876543212', 'kiran@gmail.com'),
('Sneha', '9876543213', 'sneha@gmail.com'),
('Arjun', '9876543214', 'arjun@gmail.com');


-- 2. CATEGORIES TABLE

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

INSERT INTO categories (category_name) VALUES
('Groceries'),
('Personal Care'),
('Stationery'),
('Household'),
('Food Products');


-- 3. PRODUCTS TABLE

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

INSERT INTO products
(product_name, category_id, price, stock_quantity)
VALUES
('Rice Bag', 1, 60.00, 100),
('Cooking Oil', 5, 150.00, 80),
('Soap', 2, 40.00, 120),
('Shampoo', 2, 120.00, 60),
('Notebook', 3, 50.00, 200),
('Pen', 3, 10.00, 500);


-- 4. EMPLOYEES TABLE

CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    role VARCHAR(50),
    salary DECIMAL(10,2)
);

INSERT INTO employees
(employee_name, role, salary)
VALUES
('Ramesh', 'Cashier', 18000),
('Suresh', 'Manager', 30000),
('Mahesh', 'Sales Executive', 20000),
('Anitha', 'Cashier', 18000),
('Divya', 'Sales Executive', 22000);


-- 5. BILLS TABLE

CREATE TABLE bills (
    bill_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    employee_id INT,
    bill_date DATE,
    subtotal DECIMAL(10,2),
    tax DECIMAL(10,2),
    grand_total DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO bills
(customer_id, employee_id, bill_date, subtotal, tax, grand_total)
VALUES
(1, 1, '2026-12-26', 270.00, 13.50, 283.50),
(2, 2, '2026-12-27', 360.00, 18.00, 378.00),
(3, 3, '2026-12-28', 350.00, 17.50, 367.50),
(4, 4, '2026-12-29', 140.00, 7.00, 147.00),
(5, 5, '2026-12-30', 420.00, 21.00, 441.00);


-- 6. BILL DETAILS TABLE

CREATE TABLE bill_details (
    detail_id INT PRIMARY KEY AUTO_INCREMENT,
    bill_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO bill_details
(bill_id, product_id, quantity, unit_price, total_price)
VALUES
(1, 1, 2, 60.00, 120.00),
(1, 2, 1, 150.00, 150.00),

(2, 3, 3, 40.00, 120.00),
(2, 4, 2, 120.00, 240.00),

(3, 5, 5, 50.00, 250.00),
(3, 6, 10, 10.00, 100.00),

(4, 1, 1, 60.00, 60.00),
(4, 3, 2, 40.00, 80.00),

(5, 4, 1, 120.00, 120.00),
(5, 2, 2, 150.00, 300.00);


-- 7. PAYMENTS TABLE

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    bill_id INT,
    payment_date DATE,
    payment_method VARCHAR(50),
    payment_amount DECIMAL(10,2),
    payment_status VARCHAR(30),
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id)
);

INSERT INTO payments
(bill_id, payment_date, payment_method, payment_amount, payment_status)
VALUES
(1, '2026-12-26', 'Cash', 283.50, 'Paid'),
(2, '2026-12-27', 'UPI', 378.00, 'Paid'),
(3, '2026-12-28', 'Card', 367.50, 'Paid'),
(4, '2026-12-29', 'Cash', 147.00, 'Paid'),
(5, '2026-12-30', 'UPI', 0.00, 'Pending');


-- ==========================================
-- STOCK UPDATE AFTER SALES
-- ==========================================

UPDATE products p
JOIN (
    SELECT product_id, SUM(quantity) AS sold_quantity
    FROM bill_details
    GROUP BY product_id
) s ON p.product_id = s.product_id
SET p.stock_quantity = p.stock_quantity - s.sold_quantity;


-- ==========================================
-- PROJECT QUERIES
-- ==========================================

-- 1. Display all customers

SELECT * FROM customers;


-- 2. Display all products

SELECT * FROM products;


-- 3. Display all categories

SELECT * FROM categories;


-- 4. Display all employees

SELECT * FROM employees;


-- 5. Display all bills

SELECT * FROM bills;


-- 6. Display bill details

SELECT * FROM bill_details;


-- 7. Display payment details

SELECT * FROM payments;


-- 8. Customer-wise bill details

SELECT
    b.bill_id,
    c.customer_name,
    b.bill_date,
    b.subtotal,
    b.tax,
    b.grand_total
FROM bills b
JOIN customers c
ON b.customer_id = c.customer_id;


-- 9. Product-wise sales details

SELECT
    p.product_name,
    SUM(bd.quantity) AS total_quantity_sold,
    SUM(bd.total_price) AS total_sales
FROM bill_details bd
JOIN products p
ON bd.product_id = p.product_id
GROUP BY p.product_id, p.product_name;


-- 10. Total number of customers

SELECT COUNT(*) AS total_customers
FROM customers;


-- 11. Total number of products

SELECT COUNT(*) AS total_products
FROM products;


-- 12. Total number of bills

SELECT COUNT(*) AS total_bills
FROM bills;


-- 13. Total sales amount

SELECT SUM(grand_total) AS total_sales
FROM bills;


-- 14. Average bill amount

SELECT AVG(grand_total) AS average_bill_amount
FROM bills;


-- 15. Highest bill amount

SELECT MAX(grand_total) AS highest_bill
FROM bills;


-- 16. Lowest bill amount

SELECT MIN(grand_total) AS lowest_bill
FROM bills;


-- 17. Products with price greater than 50

SELECT *
FROM products
WHERE price > 50;


-- 18. Products with low stock

SELECT *
FROM products
WHERE stock_quantity < 100;


-- 19. Paid bills

SELECT *
FROM payments
WHERE payment_status = 'Paid';


-- 20. Pending bills

SELECT *
FROM payments
WHERE payment_status = 'Pending';


-- 21. Payment method-wise sales

SELECT
    payment_method,
    SUM(payment_amount) AS total_payment
FROM payments
GROUP BY payment_method;


-- 22. Employee-wise bill count

SELECT
    e.employee_name,
    COUNT(b.bill_id) AS total_bills
FROM employees e
LEFT JOIN bills b
ON e.employee_id = b.employee_id
GROUP BY e.employee_id, e.employee_name;


-- 23. Category-wise products

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name;


-- 24. Customer-wise total spending

SELECT
    c.customer_name,
    SUM(b.grand_total) AS total_spending
FROM customers c
JOIN bills b
ON c.customer_id = b.customer_id
GROUP BY c.customer_id, c.customer_name;


-- 25. Display bills in descending order

SELECT *
FROM bills
ORDER BY grand_total DESC;


-- 26. Calculate tax amount

SELECT SUM(tax) AS total_tax
FROM bills;


-- 27. Display complete bill receipt

SELECT
    b.bill_id,
    c.customer_name,
    p.product_name,
    bd.quantity,
    bd.unit_price,
    bd.total_price,
    b.tax,
    b.grand_total
FROM bills b
JOIN customers c
ON b.customer_id = c.customer_id
JOIN bill_details bd
ON b.bill_id = bd.bill_id
JOIN products p
ON bd.product_id = p.product_id
ORDER BY b.bill_id;


-- 28. Search bills above 300

SELECT *
FROM bills
WHERE grand_total > 300;


-- 29. Total paid amount

SELECT SUM(payment_amount) AS total_paid_amount
FROM payments
WHERE payment_status = 'Paid';


-- 30. Final product stock report

SELECT
    product_name,
    stock_quantity
FROM products
ORDER BY product_name;