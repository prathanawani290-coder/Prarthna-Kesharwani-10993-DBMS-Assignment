
-- Retail Sales Analysis
-- Name: Prarthna Kesharwani
-- Roll Number: 10993
-- Database: PostgreSQL

-- 1. Create Customer table
CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY,
    Customer_Name VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    City VARCHAR(50)
);

-- 2. Create Product table
CREATE TABLE Product (
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    Price DECIMAL(10,2) CHECK (Price > 0)
);

-- 3. Create Orders table
CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Order_Date DATE NOT NULL,
    FOREIGN KEY (Customer_ID)
        REFERENCES Customer(Customer_ID)
);

-- 4. Create Order_Item table
CREATE TABLE Order_Item (
    Order_Item_ID INT PRIMARY KEY,
    Order_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity INT CHECK (Quantity > 0),
    Unit_Price DECIMAL(10,2) CHECK (Unit_Price > 0),
    FOREIGN KEY (Order_ID)
        REFERENCES Orders(Order_ID),
    FOREIGN KEY (Product_ID)
        REFERENCES Product(Product_ID)
);

-- 5. Insert sample Customer records
INSERT INTO Customer VALUES
(1, 'Rahul Sharma', 'rahul@gmail.com', 'Delhi'),
(2, 'Priya Verma', 'priya@gmail.com', 'Mumbai'),
(3, 'Aman Gupta', 'aman@gmail.com', 'Pune'),
(4, 'Neha Singh', 'neha@gmail.com', 'Delhi');

-- 6. Insert sample Product records
INSERT INTO Product VALUES
(101, 'Laptop', 'Electronics', 50000),
(102, 'Mouse', 'Electronics', 1000),
(103, 'Chair', 'Furniture', 5000),
(104, 'Book', 'Stationery', 500),
(105, 'Headphones', 'Electronics', 2000);

-- 7. Insert sample Orders records
INSERT INTO Orders VALUES
(1001, 1, '2026-01-05'),
(1002, 2, '2026-01-20'),
(1003, 1, '2026-02-10'),
(1004, 3, '2026-02-15'),
(1005, 4, '2026-03-03');

-- 8. Insert sample Order_Item records
INSERT INTO Order_Item VALUES
(1, 1001, 101, 1, 50000),
(2, 1001, 102, 2, 1000),
(3, 1002, 103, 2, 5000),
(4, 1003, 103, 1, 5000),
(5, 1003, 104, 4, 500),
(6, 1004, 102, 1, 1000),
(7, 1004, 104, 2, 500),
(8, 1005, 101, 1, 50000);

-- QUERY 1: Customer-wise order totals
-- INNER JOIN, LEFT JOIN, SUM, GROUP BY

SELECT
    c.Customer_ID,
    c.Customer_Name,
    COALESCE(SUM(oi.Quantity * oi.Unit_Price), 0)
        AS Total_Spending
FROM Customer c
LEFT JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
LEFT JOIN Order_Item oi
    ON o.Order_ID = oi.Order_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY Total_Spending DESC;

-- QUERY 2: Products that have never been ordered
-- Correlated subquery using NOT EXISTS

SELECT
    p.Product_ID,
    p.Product_Name,
    p.Category
FROM Product p
WHERE NOT EXISTS (
    SELECT 1
    FROM Order_Item oi
    WHERE oi.Product_ID = p.Product_ID
);

-- QUERY 3: Highest-value order
-- Aggregate function and subquery

SELECT
    o.Order_ID,
    c.Customer_Name,
    SUM(oi.Quantity * oi.Unit_Price) AS Order_Total
FROM Orders o
INNER JOIN Customer c
    ON o.Customer_ID = c.Customer_ID
INNER JOIN Order_Item oi
    ON o.Order_ID = oi.Order_ID
GROUP BY o.Order_ID, c.Customer_Name
HAVING SUM(oi.Quantity * oi.Unit_Price) = (
    SELECT MAX(Order_Total)
    FROM (
        SELECT SUM(Quantity * Unit_Price) AS Order_Total
        FROM Order_Item
        GROUP BY Order_ID
    ) AS Order_Totals
);

-- QUERY 4: Monthly revenue
-- GROUP BY and SUM

SELECT
    TO_CHAR(o.Order_Date, 'YYYY-MM') AS Month,
    SUM(oi.Quantity * oi.Unit_Price) AS Monthly_Revenue
FROM Orders o
INNER JOIN Order_Item oi
    ON o.Order_ID = oi.Order_ID
GROUP BY TO_CHAR(o.Order_Date, 'YYYY-MM')
ORDER BY Month;

-- QUERY 5: Category-wise sales
-- INNER JOIN, GROUP BY and HAVING

SELECT
    p.Category,
    SUM(oi.Quantity * oi.Unit_Price) AS Category_Sales
FROM Product p
INNER JOIN Order_Item oi
    ON p.Product_ID = oi.Product_ID
GROUP BY p.Category
HAVING SUM(oi.Quantity * oi.Unit_Price) > 0
ORDER BY Category_Sales DESC;

-- QUERY 6: Customers spending above average
-- Non-correlated subquery

SELECT
    c.Customer_ID,
    c.Customer_Name,
    SUM(oi.Quantity * oi.Unit_Price) AS Total_Spending
FROM Customer c
INNER JOIN Orders o
    ON c.Customer_ID = o.Customer_ID
INNER JOIN Order_Item oi
    ON o.Order_ID = oi.Order_ID
GROUP BY c.Customer_ID, c.Customer_Name
HAVING SUM(oi.Quantity * oi.Unit_Price) > (
    SELECT AVG(Customer_Total)
    FROM (
        SELECT
            SUM(oi2.Quantity * oi2.Unit_Price) AS Customer_Total
        FROM Orders o2
        INNER JOIN Order_Item oi2
            ON o2.Order_ID = oi2.Order_ID
        GROUP BY o2.Customer_ID
    ) AS Customer_Totals
)
ORDER BY Total_Spending DESC;
