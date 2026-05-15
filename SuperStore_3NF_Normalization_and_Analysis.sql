CREATE DATABASE Analysis;
GO
USE Analysis;
GO

-- Main table mein primary key add karna
ALTER TABLE SuperStoreOrders ADD row_num INT IDENTITY(1,1) PRIMARY KEY;
GO

-- =============================================
-- Customers  (customer_id, customer_name, segment)
-- Products   (product_id, product_name, category, sub_category)
-- Locations  (location_id, city, state, country, region, market)
-- Orders     (order_id, customer_id, product_id, location_id,
--             order_date, ship_date, ship_mode, sales,
--             quantity, discount, profit, shipping_cost,
--             order_priority, year)
-- =============================================
-- 3NF TABLES (Tables ko normalize karna)
-- =============================================

-- Customer ki details alag karna
CREATE TABLE Customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    customer_name NVARCHAR(150),
    segment NVARCHAR(50)
);

-- Product ki details alag karna
CREATE TABLE Products (
    product_id NVARCHAR(50) PRIMARY KEY,
    product_name NVARCHAR(255),
    category NVARCHAR(100),
    sub_category NVARCHAR(100)
);

-- Location ki details alag karna
CREATE TABLE Locations (
    location_id INT IDENTITY(1,1) PRIMARY KEY,
    state NVARCHAR(100),
    country NVARCHAR(100),
    region NVARCHAR(50),
    market NVARCHAR(50)
);

-- Orders table jo baqi tables se linked hai
CREATE TABLE Orders (
    order_row_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id NVARCHAR(50),
    customer_id INT FOREIGN KEY REFERENCES Customers(customer_id),
    product_id NVARCHAR(50) FOREIGN KEY REFERENCES Products(product_id),
    location_id INT FOREIGN KEY REFERENCES Locations(location_id),
    order_date DATE,
    ship_date DATE,
    ship_mode NVARCHAR(100),
    sales FLOAT,
    quantity INT,
    discount FLOAT,
    profit FLOAT,
    shipping_cost FLOAT,
    order_priority NVARCHAR(50),
    year INT
);
GO

-- =============================================
-- POPULATE 3NF TABLES (Data bharna)
-- =============================================

-- Customers table mein unique data daalna
INSERT INTO Customers (customer_name, segment)
SELECT DISTINCT customer_name, segment FROM SuperStoreOrders;

-- Products table mein unique product details daalna
INSERT INTO Products (product_id, product_name, category, sub_category)
SELECT product_id, MAX(product_name), MAX(category), MAX(sub_category)
FROM SuperStoreOrders GROUP BY product_id;

-- Locations table mein unique jagah ka data daalna
INSERT INTO Locations (state, country, region, market)
SELECT DISTINCT state, country, region, market FROM SuperStoreOrders;

-- Orders table ko main data se populate karna (Joins use karke)
INSERT INTO Orders 
(order_id, customer_id, product_id, location_id, 
 order_date, ship_date, ship_mode, sales, quantity, 
 discount, profit, shipping_cost, order_priority, year)

SELECT 
    s.order_id,
    c.customer_id,
    s.product_id,
    l.location_id,
    s.order_date,
    s.ship_date,
    s.ship_mode,
    s.sales,
    s.quantity,
    s.discount,
    s.profit,
    s.shipping_cost,
    s.order_priority,
    s.year

FROM SuperStoreOrders s 

INNER JOIN Customers c 
ON s.customer_name = c.customer_name 
AND s.segment = c.segment

INNER JOIN Locations l 
ON s.state = l.state 
AND s.country = l.country 
AND s.region = l.region;
GO

-- =============================================
-- ANALYSIS QUERIES (Data check karna)
-- =============================================

-- Top 150 orders dekhna
SELECT TOP 150 * FROM Orders;

-- Region wise total profit aur orders ki ginti
SELECT l.region, SUM(o.profit) AS total_profit, COUNT(o.order_id) AS total_orders
FROM Orders o
INNER JOIN Locations l ON o.location_id = l.location_id
GROUP BY l.region
ORDER BY total_profit DESC;

-- (Year) ke mutabiq sales aur profit
SELECT o.year, SUM(o.sales) AS total_sales, SUM(o.profit) AS total_profit
FROM Orders o
GROUP BY o.year
ORDER BY o.year;

-- Loss hone wali category aur sub-category
SELECT p.category, p.sub_category, COUNT(*) AS loss_orders, SUM(o.profit) AS total_loss
FROM Orders o
INNER JOIN Products p ON o.product_id = p.product_id
WHERE o.profit < 0
GROUP BY p.category, p.sub_category
ORDER BY total_loss ASC;

-- Woh categories jinka profit average profit se zyada hai
SELECT p.category, SUM(o.profit) AS total_profit
FROM Orders o
INNER JOIN Products p ON o.product_id = p.product_id
GROUP BY p.category
HAVING SUM(o.profit) > (SELECT AVG(profit) FROM Orders);

-- Category aur Segment ke mutabiq profit
SELECT p.category, c.segment, SUM(o.profit) AS total_profit
FROM Orders o
INNER JOIN Products p ON o.product_id = p.product_id
INNER JOIN Customers c ON o.customer_id = c.customer_id
GROUP BY p.category, c.segment
ORDER BY total_profit DESC;

-- Region aur Category ke hisaab se sales aur profit
SELECT l.region, p.category, SUM(o.sales) AS total_sales, SUM(o.profit) AS total_profit
FROM Orders o
INNER JOIN Locations l ON o.location_id = l.location_id
INNER JOIN Products p ON o.product_id = p.product_id
GROUP BY l.region, p.category
ORDER BY total_sales DESC;

-- Woh customers jinhone 5 se zyada orders diye hain
SELECT c.customer_name, COUNT(o.order_id) AS total_orders
FROM Orders o
INNER JOIN Customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 5
ORDER BY total_orders DESC;
GO

-- =============================================
-- VIEWS (Report ke liye queries save karna)
-- =============================================

-- Sirf profit wale orders ki view
CREATE VIEW vw_ProfitableOrders AS
SELECT order_id, customer_id, product_id, location_id, sales, profit, year
FROM Orders WHERE profit > 0;
GO

-- Sirf loss wale orders ki view
CREATE VIEW vw_LossOrders AS
SELECT order_id, customer_id, product_id, location_id, profit
FROM Orders WHERE profit < 0;
GO

-- Saalana Summary (Yearly Report) ka view
CREATE VIEW vw_YearlySummary AS
SELECT year, COUNT(order_id) AS total_orders, SUM(sales) AS total_sales, SUM(profit) AS total_profit
FROM Orders
GROUP BY year;
GO

-- Views ko chalana
SELECT * FROM vw_ProfitableOrders;
SELECT * FROM vw_LossOrders;
SELECT * FROM vw_YearlySummary;




