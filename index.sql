

-- Step 1: Create the original unnormalized table for reference
CREATE TABLE ProductDetail_Original (
    OrderID INT,
    CustomerName VARCHAR(100),
    Products VARCHAR(500)
);

-- Insert the original data
INSERT INTO ProductDetail_Original (OrderID, CustomerName, Products) VALUES
(101, 'John Doe', 'Laptop, Mouse'),
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),
(103, 'Emily Clark', 'Phone');

-- Step 2: Create the 1NF normalized table
CREATE TABLE ProductDetail_1NF (
    OrderID INT,
    CustomerName VARCHAR(100),
    Product VARCHAR(100),
    PRIMARY KEY (OrderID, Product)
);

-- Step 3: Transform data to 1NF by splitting multi-valued attributes
INSERT INTO ProductDetail_1NF (OrderID, CustomerName, Product) VALUES
-- Order 101 - John Doe
(101, 'John Doe', 'Laptop'),
(101, 'John Doe', 'Mouse'),
-- Order 102 - Jane Smith
(102, 'Jane Smith', 'Tablet'),
(102, 'Jane Smith', 'Keyboard'),
(102, 'Jane Smith', 'Mouse'),
-- Order 103 - Emily Clark
(103, 'Emily Clark', 'Phone');

-- Verification query to show the 1NF result
SELECT * FROM ProductDetail_1NF 
ORDER BY OrderID, Product;

/*
EXPLANATION OF 1NF TRANSFORMATION:
✅ Each cell now contains atomic values (single product names)
✅ No repeating groups or arrays within columns
✅ Each row represents a unique combination of OrderID and Product
✅ Composite primary key (OrderID, Product) ensures uniqueness

PROBLEM ANALYSIS:
The OrderDetails table violates 2NF because:
- It has a composite primary key (OrderID, Product)
- CustomerName depends only on OrderID (partial dependency)
- Non-key attribute (CustomerName) doesn't depend on the full primary key

SOLUTION APPROACH:
- Decompose into two tables to eliminate partial dependencies
- Orders table: OrderID → CustomerName
- OrderDetails table: (OrderID, Product) → Quantity
*/

-- Step 1: Create the original 1NF table for reference
CREATE TABLE OrderDetails_1NF (
    OrderID INT,
    CustomerName VARCHAR(100),
    Product VARCHAR(100),
    Quantity INT,
    PRIMARY KEY (OrderID, Product)
);

-- Insert the given data
INSERT INTO OrderDetails_1NF (OrderID, CustomerName, Product, Quantity) VALUES
(101, 'John Doe', 'Laptop', 2),
(101, 'John Doe', 'Mouse', 1),
(102, 'Jane Smith', 'Tablet', 3),
(102, 'Jane Smith', 'Keyboard', 1),
(102, 'Jane Smith', 'Mouse', 2),
(103, 'Emily Clark', 'Phone', 1);

-- Step 2: Create 2NF normalized tables

-- Table 1: Orders - stores order and customer information
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL
);

-- Table 2: OrderDetails - stores product quantities per order
CREATE TABLE OrderDetails_2NF (
    OrderID INT,
    Product VARCHAR(100),
    Quantity INT NOT NULL,
    PRIMARY KEY (OrderID, Product),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Step 3: Populate the 2NF tables

-- Insert unique orders and customers
INSERT INTO Orders (OrderID, CustomerName) VALUES
(101, 'John Doe'),
(102, 'Jane Smith'),
(103, 'Emily Clark');

-- Insert order details without customer names (eliminating partial dependency)
INSERT INTO OrderDetails_2NF (OrderID, Product, Quantity) VALUES
(101, 'Laptop', 2),
(101, 'Mouse', 1),
(102, 'Tablet', 3),
(102, 'Keyboard', 1),
(102, 'Mouse', 2),
(103, 'Phone', 1);

-- Verification queries to show the 2NF result
SELECT 'Orders Table:' as TableName;
SELECT * FROM Orders ORDER BY OrderID;

SELECT 'OrderDetails Table:' as TableName;
SELECT * FROM OrderDetails_2NF ORDER BY OrderID, Product;

-- Query to reconstruct the original view using JOINs
SELECT 'Reconstructed View (using JOIN):' as Description;
SELECT o.OrderID, o.CustomerName, od.Product, od.Quantity
FROM Orders o
JOIN OrderDetails_2NF od ON o.OrderID = od.OrderID
ORDER BY o.OrderID, od.Product;

/*
EXPLANATION OF 2NF TRANSFORMATION:
✅ Eliminated partial dependencies
✅ CustomerName now fully depends on OrderID in the Orders table
✅ Quantity depends on the full composite key (OrderID, Product) in OrderDetails
✅ Data integrity maintained through foreign key relationships
✅ Reduced data redundancy (customer names stored only once per order)

BENEFITS OF 2NF:
- Eliminates data redundancy
- Prevents update anomalies
- Reduces storage space
- Maintains data consistency
- Easier to maintain customer information
*/

-- Show the difference in storage efficiency
SELECT 'Storage Comparison:' as Analysis;
SELECT 
    'Before 2NF' as Approach,
    COUNT(*) as Total_Rows,
    SUM(LENGTH(CustomerName)) as Customer_Name_Storage
FROM OrderDetails_1NF
UNION ALL
SELECT 
    'After 2NF' as Approach,
    (SELECT COUNT(*) FROM Orders) + (SELECT COUNT(*) FROM OrderDetails_2NF) as Total_Rows,
    SUM(LENGTH(CustomerName)) as Customer_Name_Storage
FROM Orders;

-- Demonstrate the flexibility of 2NF structure
SELECT 'Customer Order Summary:' as Report;
SELECT 
    o.CustomerName,
    COUNT(DISTINCT od.Product) as Different_Products,
    SUM(od.Quantity) as Total_Items
FROM Orders o
JOIN OrderDetails_2NF od ON o.OrderID = od.OrderID
GROUP BY o.OrderID, o.CustomerName
ORDER BY Total_Items DESC;

