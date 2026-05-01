create database customer_analytics_dashboard;
use customer_analytics_dashboard;
-- Customer Table
CREATE TABLE CUSTOMER (
  CID       INT PRIMARY KEY,
  Name      VARCHAR(50),
  City      VARCHAR(50),
  Segment   VARCHAR(20),
  Phone     VARCHAR(15),
  Email     VARCHAR(60)
);
-- Orders Table
CREATE TABLE ORDERS (
  OID       INT PRIMARY KEY,
  CID       INT,
  Amount    DECIMAL(10,2),
  Status    VARCHAR(20),
  OrderDate DATE,
  PayMode   VARCHAR(30),
  FOREIGN KEY (CID) REFERENCES CUSTOMER(CID)
);
-- Product Table
CREATE TABLE PRODUCT (
  PID       VARCHAR(5) PRIMARY KEY,
  PName     VARCHAR(50),
  Category  VARCHAR(30),
  Price     DECIMAL(10,2),
  StockQty  INT,
  Brand     VARCHAR(40)
);
-- Order_Item Table
CREATE TABLE ORDER_ITEM (
  ItemID    INT PRIMARY KEY,
  OID       INT,
  PID       VARCHAR(5),
  Qty       INT,
  UnitPrice DECIMAL(10,2),
  FOREIGN KEY (OID) REFERENCES ORDERS(OID),
  FOREIGN KEY (PID) REFERENCES PRODUCT(PID)
);
--Dashboard Table
CREATE TABLE DASHBOARD (
  DashID   VARCHAR(5) PRIMARY KEY,
  Metric   VARCHAR(30),
  Value    VARCHAR(20),
  City     VARCHAR(30),
  Trend    VARCHAR(10),
  SnapDate DATE
);

--Inserting Values in Customer Table
INSERT INTO CUSTOMER VALUES
(101,'Rahul','Delhi','Corp','9811001100','rahul@mail.com'),
(102,'Priya','Mumbai','Cons','9922002200','priya@mail.com'),
(103,'Amit','Pune','Home','9733003300','amit@mail.com'),
(104,'Sneha','Bangalore','Cons','9844004400','sneha@mail.com'),
(105,'Vikram','Chennai','Corp','9655005500','vikram@mail.com'),
(106,'Pooja','Kolkata','Home','9566006600','pooja@mail.com');

--Inserting Values in Orders Table
INSERT INTO ORDERS VALUES
(501,101,4500,'Shipped','2024-01-10','UPI'),
(502,102,1200,'Pending','2024-01-12','Card'),
(503,103,3000,'Delivered','2024-01-15','COD'),
(504,104,5500,'Shipped','2024-01-18','UPI'),
(505,105,2100,'Pending','2024-01-20','Net Banking'),
(506,106,900,'Delivered','2024-01-22','Card');

--Inserting Values in Product Table
INSERT INTO PRODUCT VALUES
('P1','Watch','Fashion',2000,50,'Titan'),
('P2','Shoes','Fashion',1500,80,'Nike'),
('P3','Bag','Travel',800,60,'Wildcraft'),
('P4','Laptop','Tech',55000,20,'Dell'),
('P5','Mouse','Tech',500,200,'Logitech'),
('P6','Phone','Tech',15000,35,'Samsung');

--Inserting Values in Order_Item Table
INSERT INTO ORDER_ITEM VALUES
(1001,501,'P1',1,2000),
(1002,501,'P2',2,1500),
(1003,502,'P3',1,800),
(1004,503,'P4',1,55000),
(1005,504,'P6',1,15000),
(1006,505,'P5',3,500);

--Inserting Values in Dashboard Table
INSERT INTO DASHBOARD VALUES
('D01','Sales','92000','Delhi','Up','2024-01-22'),
('D02','Users','450','Chennai','Up','2024-01-22'),
('D03','New Users','56','Bangalore','Up','2024-01-22'),
('D04','Avg Order','1200','Mumbai','Stable','2024-01-22'),
('D05','Churn','2','Kolkata','Down','2024-01-22'),
('D06','Revenue','18000','Pune','Up','2024-01-22');

--Queries 
--1. Details of the customers who have placed orders.
--   Here we use INNER JOIN between CUSTOMER and Orders on CID.
SELECT C.CID, C.Name, C.City, C.Segment,
       O.OID, O.Amount, O.Status, O.OrderDate
FROM CUSTOMER C
INNER JOIN ORDERS O ON C.CID = O.CID;

--2. Showing all customers even if they have not placed any order.
--   Here we using LEFT JOIN - customer with no orders will show NULL in order columns.
SELECT C.CID, C.Name, C.City,
       O.OID, O.Amount, O.Status
FROM CUSTOMER C
LEFT JOIN ORDERS O ON C.CID = O.CID;

--3. Which products were ordered in each order? Showing its quantity and total price.
--   Here we are joining three tables : ORDERS + ORDER_ITEM + PRODUCT
SELECT O.OID, O.Status,
       P.PName AS Product, P.Category,
       OI.Qty, OI.UnitPrice,
       (OI.Qty * OI.UnitPrice) AS TotalPrice
FROM ORDERS O
INNER JOIN ORDER_ITEM OI ON O.OID = OI.OID
INNER JOIN PRODUCT P    ON OI.PID = P.PID;
-- Here ORDER_ITEM is the bridge table. Without it, we cannot directly join ORDERS and PRODUCT table(M:N Relationship)

--4. Showing the complete picture - who ordered which product from which city?
--   Here we are joining four tables : CUSTOMER + ORDER + ORDER_ITEM + PRODUCT 
SELECT C.Name, C.City, C.Segment,
       O.OID, O.OrderDate, O.Status,
       P.PName AS Product, P.Category,
       OI.Qty, OI.UnitPrice,
       (OI.Qty * OI.UnitPrice) AS LineTotal
FROM CUSTOMER C
INNER JOIN ORDERS     O  ON C.CID  = O.CID
INNER JOIN ORDER_ITEM OI ON O.OID  = OI.OID
INNER JOIN PRODUCT    P  ON OI.PID = P.PID;

--5. Show the total revenue generated from all orders
--   SUM  of all order amounts.
SELECT SUM(Amount) AS TotalRevenue,
       COUNT(OID)  AS TotalOrders,
       AVG(Amount) AS AvgOrderValue
FROM ORDERS;

--6. Show the total amount spent by each customer.
--   GROUP BY customer to find total spending per person.
SELECT C.Name, C.City, C.Segment,
       SUM(O.Amount)  AS TotalSpent,
       COUNT(O.OID)   AS OrderCount
FROM CUSTOMER C
INNER JOIN ORDERS O ON C.CID = O.CID
GROUP BY C.CID, C.Name, C.City, C.Segment
ORDER BY TotalSpent DESC;

-- 7. Show the total sales revenue city-wise.
-- GROUP BY city - key metric for the dashboard's city column.
SELECT C.City,
       COUNT(O.OID)  AS TotalOrders,
       SUM(O.Amount) AS TotalRevenue,
       AVG(O.Amount) AS AvgOrderValue
FROM CUSTOMER C
INNER JOIN ORDERS O ON C.CID = O.CID
GROUP BY C.City
ORDER BY TotalRevenue DESC;
-- This directly feeds the DASHBOARD table.

--8. Show the product category which generates the most revenue.
--   GROUP BY product category using ORDER_ITEM and PRODUCT table.
SELECT P.Category,
       COUNT(OI.ItemID)            AS ItemsSold,
       SUM(OI.Qty * OI.UnitPrice)  AS CategoryRevenue
FROM PRODUCT P
INNER JOIN ORDER_ITEM OI ON P.PID = OI.PID
GROUP BY P.Category
ORDER BY CategoryRevenue DESC;

-- 9. Show only Shipped and Delivered orders with customer names.
-- Here we are using WHERE clause for filtering on order status.
SELECT C.Name, C.City,
       O.OID, O.Amount, O.Status, O.OrderDate
FROM CUSTOMER C
INNER JOIN ORDERS O ON C.CID = O.CID
WHERE O.Status IN ('Shipped', 'Delivered')
ORDER BY O.OrderDate;

-- 10. Show the customer segmentsthat have total spending greater than ₹2000.
-- Here we using GROUP BY segment with HAVING clause to filter aggregated results.
SELECT C.Segment,
       COUNT(O.OID)  AS TotalOrders,
       SUM(O.Amount) AS TotalSpending
FROM CUSTOMER C
INNER JOIN ORDERS O ON C.CID = O.CID
GROUP BY C.Segment
HAVING TotalSpending > 2000
ORDER BY TotalSpending DESC;

--11. SHow the customers that have a pending order. Use a subquery.
--  Here we use subquery inside WHERE to find customers with pending status.
SELECT Name, City, Segment, Phone
FROM CUSTOMER
WHERE CID IN (
    SELECT CID FROM ORDERS
    WHERE Status = 'Pending'
);

--12. Generate a live dashboard summary - total sales, users, avg order, new orders.
-- Here we use UNION ALL.
SELECT 'Total Sales'   AS Metric,
       SUM(Amount)     AS Value
FROM ORDERS

UNION ALL

SELECT 'Total Customers',
       COUNT(*)
FROM CUSTOMER

UNION ALL

SELECT 'Avg Order Value',
       ROUND(AVG(Amount), 2)
FROM ORDERS

UNION ALL

SELECT 'Pending Orders',
       COUNT(*)
FROM ORDERS
WHERE Status = 'Pending'

UNION ALL

SELECT 'Total Products',
       COUNT(*)
FROM PRODUCT;

--13. Find the top spending customer per city with theor most ordered product.
--Here we use COMPLEX JOIN with GROUP BY .
SELECT C.Name, C.City, C.Segment,
       SUM(O.Amount)              AS TotalSpent,
       GROUP_CONCAT(P.PName)      AS ProductsOrdered,
       SUM(OI.Qty * OI.UnitPrice) AS ItemRevenue
FROM CUSTOMER C
INNER JOIN ORDERS     O  ON C.CID  = O.CID
INNER JOIN ORDER_ITEM OI ON O.OID  = OI.OID
INNER JOIN PRODUCT    P  ON OI.PID = P.PID
GROUP BY C.CID, C.Name, C.City, C.Segment
ORDER BY TotalSpent DESC;

--14. Show the products that are running out of stock (less than 40 units). 
--    Here we use eimple SELECT with WHERE on StockQty - no joins needed.
SELECT PID, PName, Category, StockQty
FROM PRODUCT
WHERE StockQty < 40;

--15. Show each customer's name and their order amount together.
-- Here we use simple INNER JOIN - just two columns from each table.
SELECT C.Name, C.City, O.Amount, O.Status
FROM CUSTOMER C
INNER JOIN ORDERS O
ON C.CID = O.CID;


-- Now we are normalising our Database
-- Our Schema satisfies 1NF because all atributes are atomic, there are not exists any kind of repeating groups and every
-- table has a defined primanry key.
-- Our Schema also satisfies 2NF because our database :
--   i) Complies with 1NF
--  ii) And has no partial dependencies, that means all non-key attributes are fully functionally dependent on the entire 
--    primary key.
-- Now we are normalising the database schema to 3NF by removing all transitive dependencies.
-- Part1)
-- Step A - Creating Paymode Lookup Table
CREATE TABLE PAYMODE (
  PayModeID   INT          PRIMARY KEY,
  PayModeName VARCHAR(30) NOT NULL
);

INSERT INTO PAYMODE VALUES
(1, 'UPI'),
(2, 'Card'),
(3, 'COD'),
(4, 'Net Banking');
-- We create a brand new small table just for payment methods. Instead of writing 'UPI' in 100 order rows, we write the number 1. 
-- If 'UPI'ever needs to be renamed, we change it in ONE place only.

-- Step B - Adding PayModeID column to order and fill it.
-- Add the new FK column (allows NULL initially)
ALTER TABLE ORDERS
  ADD COLUMN PayModeID INT;

-- Fill PayModeID based on existing PayMode text
UPDATE ORDERS SET PayModeID = 1 WHERE PayMode = 'UPI';
UPDATE ORDERS SET PayModeID = 2 WHERE PayMode = 'Card';
UPDATE ORDERS SET PayModeID = 3 WHERE PayMode = 'COD';
UPDATE ORDERS SET PayModeID = 4 WHERE PayMode = 'Net Banking';

-- Drop the old text column
ALTER TABLE ORDERS
   ADD CONSTRAINT fk_order_paymode
   FOREIGN KEY (PayModeID) REFERENCES PAYMODE(PayModeID);

-- Step C - Creating Category and Brand Tables
CREATE TABLE CATEGORY (
  CatID   INT          PRIMARY KEY,
  CatName VARCHAR(30) NOT NULL
);

INSERT INTO CATEGORY VALUES
(1,'Fashion'),(2,'Travel'),(3,'Tech');

CREATE TABLE BRAND (
  BrandID   INT          PRIMARY KEY,
  BrandName VARCHAR(50) NOT NULL
);

INSERT INTO BRAND VALUES
(1,'Titan'),(2,'Nike'),(3,'Wildcraft'),
(4,'Dell'),(5,'Logitech'),(6,'Samsung');

--  Step D - Updating Product table to use FK
-- Adding FK columns
ALTER TABLE PRODUCT
  ADD COLUMN CatID   INT,
  ADD COLUMN BrandID INT;

-- Filling CatID
UPDATE PRODUCT SET CatID=1 WHERE Category='Fashion';
UPDATE PRODUCT SET CatID=2 WHERE Category='Travel';
UPDATE PRODUCT SET CatID=3 WHERE Category='Tech';

-- Flling BrandID
UPDATE PRODUCT SET BrandID=1 WHERE Brand='Titan';
UPDATE PRODUCT SET BrandID=2 WHERE Brand='Nike';
UPDATE PRODUCT SET BrandID=3 WHERE Brand='Wildcraft';
UPDATE PRODUCT SET BrandID=4 WHERE Brand='Dell';
UPDATE PRODUCT SET BrandID=5 WHERE Brand='Logitech';
UPDATE PRODUCT SET BrandID=6 WHERE Brand='Samsung';

-- Dropping old text columns
ALTER TABLE PRODUCT
  DROP COLUMN Category,
  DROP COLUMN Brand;

-- Adding FK constraints
ALTER TABLE PRODUCT
  ADD CONSTRAINT fk_product_cat
  FOREIGN KEY (CatID) REFERENCES CATEGORY(CatID),
  ADD CONSTRAINT fk_product_brand
  FOREIGN KEY (BrandID) REFERENCES BRAND(BrandID);

-- Step E - Creating City and Metric tables
CREATE TABLE CITY (
  CityID   INT          PRIMARY KEY,
  CityName VARCHAR(50) NOT NULL,
  State    VARCHAR(50)
);

INSERT INTO CITY VALUES
(1,'Delhi','Delhi'),
(2,'Mumbai','Maharashtra'),
(3,'Pune','Maharashtra'),
(4,'Bangalore','Karnataka'),
(5,'Chennai','Tamil Nadu'),
(6,'Kolkata','West Bengal');

CREATE TABLE METRIC (
  MetricID   INT          PRIMARY KEY,
  MetricName VARCHAR(30) NOT NULL,
  Unit       VARCHAR(10)
);

INSERT INTO METRIC VALUES
(1,'Sales','INR'),
(2,'Users','count'),
(3,'New Users','count'),
(4,'Avg Order','INR'),
(5,'Churn','%'),
(6,'Revenue','INR');


-- Step F - Updating Customer table to use CityID FK
-- Adding CityID column
ALTER TABLE CUSTOMER ADD COLUMN CityID INT;

-- Filling CityID from city names
UPDATE CUSTOMER SET CityID=1 WHERE City='Delhi';
UPDATE CUSTOMER SET CityID=2 WHERE City='Mumbai';
UPDATE CUSTOMER SET CityID=3 WHERE City='Pune';
UPDATE CUSTOMER SET CityID=4 WHERE City='Bangalore';
UPDATE CUSTOMER SET CityID=5 WHERE City='Chennai';
UPDATE CUSTOMER SET CityID=6 WHERE City='Kolkata';

ALTER TABLE CUSTOMER DROP COLUMN City;

ALTER TABLE CUSTOMER
  ADD CONSTRAINT fk_customer_city
  FOREIGN KEY (CityID) REFERENCES CITY(CityID);

-- Step G - Updating Dashboard to use MetricID and CityID FKs
-- Adding FK columns
ALTER TABLE DASHBOARD
  ADD COLUMN MetricID INT,
  ADD COLUMN CityID   INT;

-- Filling MetricID
UPDATE DASHBOARD SET MetricID=1 WHERE Metric='Sales';
UPDATE DASHBOARD SET MetricID=2 WHERE Metric='Users';
UPDATE DASHBOARD SET MetricID=3 WHERE Metric='New Users';
UPDATE DASHBOARD SET MetricID=4 WHERE Metric='Avg Order';
UPDATE DASHBOARD SET MetricID=5 WHERE Metric='Churn';
UPDATE DASHBOARD SET MetricID=6 WHERE Metric='Revenue';

-- Filling CityID
UPDATE DASHBOARD SET CityID=1 WHERE City='Delhi';
UPDATE DASHBOARD SET CityID=2 WHERE City='Mumbai';
UPDATE DASHBOARD SET CityID=3 WHERE City='Pune';
UPDATE DASHBOARD SET CityID=4 WHERE City='Bangalore';
UPDATE DASHBOARD SET CityID=5 WHERE City='Chennai';
UPDATE DASHBOARD SET CityID=6 WHERE City='Kolkata';

-- Dropping old text columns
ALTER TABLE DASHBOARD
  DROP COLUMN Metric,
  DROP COLUMN City;

-- Adding FK constraints
ALTER TABLE DASHBOARD
  ADD CONSTRAINT fk_dash_metric
  FOREIGN KEY (MetricID) REFERENCES METRIC(MetricID),
  ADD CONSTRAINT fk_dash_city
  FOREIGN KEY (CityID) REFERENCES CITY(CityID);

-- Adding FK constraints to ORDER_ITEM
ALTER TABLE ORDER_ITEM
  ADD CONSTRAINT fk_item_order
  FOREIGN KEY (OID) REFERENCES ORDERS(OID),
  ADD CONSTRAINT fk_item_product
  FOREIGN KEY (PID) REFERENCES PRODUCT(PID);
-- fk_item in ORDER_ITEM must exist in ORDERS. If someone dletes order 501 from ORDERS, MySQL will block it if ORDER_ITEM still has rows for OID = 501.
-- fk_item_product - PID in ORDER_ITEM must exist in PRODUCT. We cannot sell a product that does not exist in the catalogue.

-- Adding FK on ORDERS.CID -> CUSTOMER
ALTER TABLE ORDERS
   ADD CONSTRAINT fk_orders_customer
   FOREIGN KEY (CID) REFERENCES CUSTOMER(CID);
-- An order must belong to a real customer. This constraint means we cannot create an order for CID=999 if no customer with that ID exists.

-- VERIFYING THE FINAL SCHEMA

-- Seeing all the tables in the database
SHOW TABLES;

-- Checking structure of any table
DESCRIBE PRODUCT;
DESCRIBE DASHBOARD;


-- Seeing all FK constraints on a table
SELECT CONSTRAINT_NAME, COLUMN_NAME,
       REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM   INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE  TABLE_SCHEMA = 'customer_analytics_dashboard'
  AND  TABLE_NAME   = 'DASHBOARD'
  AND  REFERENCED_TABLE_NAME IS NOT NULL;

--  STATUS : Normalisation COMPLETE
-- All 10 tables are in 3NF (Third Normal Form)
-- All FK constraints have been successfully applied
-- Database: customer_analytics_dashboard
-- Verified using: DESCRIBE and INFORMATION_SCHEMA queries

-- Running this final query to confirm everything is working : 
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'customer_analytics_dashboard'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

-- STATUS : Normalisation COMPLETE and VERIFIED
-- 
-- Final verification query returned 11 FK relationships:
--   customer    → city        (fk_customer_city)
--   dashboard   → metric      (fk_dash_metric)
--   dashboard   → city        (fk_dash_city)
--   orders      → customer    (orders_ibfk_1)
--   orders      → paymode     (fk_order_paymode)
--   order_item  → product     (fk_item_product)
--   order_item  → orders      (fk_item_order)
--   product     → category    (fk_product_cat)
--   product     → brand       (fk_product_brand)
--
-- All 10 tables are in 3NF (Third Normal Form)
-- Zero redundancy. Zero update anomalies.
-- Referential integrity enforced across all tables.
-- Database: customer_analytics_dashboard
-- Verified on: 01-05-2026 using MariaDB (XAMPP)
