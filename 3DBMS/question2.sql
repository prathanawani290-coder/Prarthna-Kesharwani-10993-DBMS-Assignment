
-- Library Database Practical
-- Name: Prarthna Kesharwani
-- Roll Number: 10993
-- Database: PostgreSQL

-- =====================================
-- PART 1: CREATE TABLES
-- =====================================

CREATE TABLE IF NOT EXISTS Customer_ra (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Product_ra (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS Orders_ra (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer_ra(customer_id)
);

CREATE TABLE IF NOT EXISTS Order_Item_ra (
    order_id INT,
    product_id INT,
    quantity INT CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders_ra(order_id),
    FOREIGN KEY (product_id) REFERENCES Product_ra(product_id)
);

INSERT IGNORE INTO Customer_ra VALUES
(1, 'Aman'), (2, 'Riya'), (3, 'Karan');

INSERT IGNORE INTO Product_ra VALUES
(101, 'Keyboard', 'Electronics', 800),
(102, 'Mouse', 'Electronics', 400),
(103, 'Notebook', 'Stationery', 100),
(104, 'Pen', 'Stationery', 20);

INSERT IGNORE INTO Orders_ra VALUES
(1, 1, '2026-11-05'),
(2, 2, '2026-11-15'),
(3, 1, '2026-12-02');

INSERT IGNORE INTO Order_Item_ra VALUES
(1, 101, 1), (1, 102, 2),
(2, 103, 5), (3, 101, 2);

SELECT c.customer_name,
       COALESCE(SUM(oi.quantity * p.price), 0) AS total_spent
FROM Customer_ra c
LEFT JOIN Orders_ra o ON c.customer_id = o.customer_id
LEFT JOIN Order_Item_ra oi ON o.order_id = oi.order_id
LEFT JOIN Product_ra p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name;

SELECT p.product_name
FROM Product_ra p
LEFT JOIN Order_Item_ra oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

SELECT o.order_id,
       SUM(oi.quantity * p.price) AS order_total
FROM Orders_ra o
JOIN Order_Item_ra oi ON o.order_id = oi.order_id
JOIN Product_ra p ON oi.product_id = p.product_id
GROUP BY o.order_id
ORDER BY order_total DESC
LIMIT 1;

SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
       SUM(oi.quantity * p.price) AS revenue
FROM Orders_ra o
JOIN Order_Item_ra oi ON o.order_id = oi.order_id
JOIN Product_ra p ON oi.product_id = p.product_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

SELECT p.category,
       SUM(oi.quantity * p.price) AS sales
FROM Product_ra p
JOIN Order_Item_ra oi ON p.product_id = oi.product_id
GROUP BY p.category;

WITH customer_totals AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(oi.quantity * p.price), 0) AS total_spent
    FROM Customer_ra c
    LEFT JOIN Orders_ra o ON c.customer_id = o.customer_id
    LEFT JOIN Order_Item_ra oi ON o.order_id = oi.order_id
    LEFT JOIN Product_ra p ON oi.product_id = p.product_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT *
FROM customer_totals
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_totals);