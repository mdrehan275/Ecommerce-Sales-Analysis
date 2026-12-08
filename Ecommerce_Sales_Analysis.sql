USE ecommerce_sales;

SELECT DATABASE();

USE ecommerce_sales;

CREATE TABLE superstore (
    `Row ID` INT,
    `Order ID` VARCHAR(30),
    `Order Date` DATE,
    `Ship Date` DATE,
    `Ship Mode` VARCHAR(30),
    `Customer ID` VARCHAR(30),
    `Customer Name` VARCHAR(100),
    `Segment` VARCHAR(30),
    `Country/Region` VARCHAR(50),
    `City` VARCHAR(100),
    `State/Province` VARCHAR(100),
    `Postal Code` VARCHAR(20),
    `Region` VARCHAR(30),
    `Product ID` VARCHAR(30),
    `Category` VARCHAR(50),
    `Sub-Category` VARCHAR(50),
    `Product Name` VARCHAR(255),
    `Sales` DECIMAL(12,3),
    `Quantity` INT,
    `Discount` DECIMAL(5,2),
    `Profit` DECIMAL(12,3)
);

LOAD DATA LOCAL INFILE
'C:/Users/ADMIN/Desktop/Ecommerce_Sales_Analysis/Dataset/superstore_mysql.csv'
INTO TABLE superstore
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SHOW WARNINGS;

SELECT COUNT(*) FROM superstore;

SELECT * FROM superstore
LIMIT 10;

TRUNCATE TABLE superstore;

LOAD DATA LOCAL INFILE
'C:/Users/ADMIN/Desktop/Ecommerce_Sales_Analysis/Dataset/superstore_mysql.csv'
INTO TABLE superstore
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    `Row ID`,
    `Order ID`,
    @order_date,
    @ship_date,
    `Ship Mode`,
    `Customer ID`,
    `Customer Name`,
    `Segment`,
    `Country/Region`,
    `City`,
    `State/Province`,
    `Postal Code`,
    `Region`,
    `Product ID`,
    `Category`,
    `Sub-Category`,
    `Product Name`,
    `Sales`,
    `Quantity`,
    `Discount`,
    `Profit`
)
SET
    `Order Date` = STR_TO_DATE(@order_date, '%d-%m-%Y'),
    `Ship Date` = STR_TO_DATE(@ship_date, '%d-%m-%Y');
    
    SELECT COUNT(*) FROM superstore;
    
    SELECT
    `Order Date`,
    `Ship Date`
FROM superstore
LIMIT 10;

SELECT
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM superstore;

SELECT
    Category,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY Category
ORDER BY Total_Sales DESC;

SELECT
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY Region
ORDER BY Total_Sales DESC;

SELECT
    Segment,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY Segment
ORDER BY Total_Sales DESC;

SELECT
    `Sub-Category`,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY `Sub-Category`
ORDER BY Total_Sales DESC;

SELECT
    `Ship Mode`,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY `Ship Mode`
ORDER BY Total_Sales DESC;

SELECT
    `Customer Name`,
    SUM(Sales) AS Total_Sales
FROM superstore
GROUP BY `Customer Name`
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    `Product Name`,
    SUM(Sales) AS Total_Sales
FROM superstore
GROUP BY `Product Name`
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    MONTH(`Order Date`) AS Order_Month,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY
    YEAR(`Order Date`),
    MONTH(`Order Date`)
ORDER BY
    Order_Year,
    Order_Month;
    
SELECT
    `State/Province`,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM superstore
GROUP BY `State/Province`
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    SUM(Profit) AS Total_Profit,
    SUM(Sales) AS Total_Sales,
    ROUND(
        (SUM(Profit) / SUM(Sales)) * 100, 2
    ) AS Profit_Margin_Percentage
FROM superstore;

SELECT
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    ROUND(
        SUM(Sales) / COUNT(DISTINCT `Order ID`), 2
    ) AS Average_Order_Value
FROM superstore;

SELECT
    Category,
    ROUND(AVG(Discount), 2) AS Average_Discount
FROM superstore
GROUP BY Category
ORDER BY Average_Discount DESC;

SELECT
    Category,
    ROUND(AVG(Profit), 2) AS Average_Profit
FROM superstore
GROUP BY Category
ORDER BY Average_Profit DESC;

SELECT
    Category,
    ROUND(AVG(Sales), 2) AS Average_Sales
FROM superstore
GROUP BY Category
ORDER BY Average_Sales DESC;

SELECT
    Region,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY Region
ORDER BY Total_Orders DESC;

SELECT
    Segment,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY Segment
ORDER BY Total_Orders DESC;

SELECT
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY `Ship Mode`
ORDER BY Total_Orders DESC;

SELECT
    City,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY City
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    City,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY City
ORDER BY Total_Profit DESC
LIMIT 10;

SELECT
    `Customer Name`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `Customer Name`
ORDER BY Total_Profit DESC
LIMIT 10;

SELECT
    `Product Name`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `Product Name`
ORDER BY Total_Profit DESC
LIMIT 10;

SELECT
    `Product Name`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `Product Name`
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    ROUND(
        (SUM(Profit) / SUM(Sales)) * 100, 2
    ) AS Profit_Margin_Percentage
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    QUARTER(`Order Date`) AS Order_Quarter,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY
    YEAR(`Order Date`),
    QUARTER(`Order Date`)
ORDER BY
    Order_Year,
    Order_Quarter;
    
SELECT
    YEAR(`Order Date`) AS Order_Year,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    ROUND(
        SUM(Sales) / COUNT(DISTINCT `Order ID`), 2
    ) AS Average_Order_Value
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    SUM(Quantity) AS Total_Quantity
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    MONTH(`Order Date`) AS Order_Month,
    MONTHNAME(`Order Date`) AS Month_Name,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY
    MONTH(`Order Date`),
    MONTHNAME(`Order Date`)
ORDER BY Total_Sales DESC;

SELECT
    MONTH(`Order Date`) AS Order_Month,
    MONTHNAME(`Order Date`) AS Month_Name,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY
    MONTH(`Order Date`),
    MONTHNAME(`Order Date`)
ORDER BY Total_Profit DESC;

SELECT
    Segment,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY
    Segment,
    Category
ORDER BY
    Segment,
    Total_Sales DESC;
    
SELECT
    Segment,
    Category,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY
    Segment,
    Category
ORDER BY
    Segment,
    Total_Profit DESC;
    
SELECT
    Region,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY
    Region,
    Category
ORDER BY
    Region,
    Total_Sales DESC;
    
SELECT
    `Ship Mode`,
    Category,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY
    `Ship Mode`,
    Category
ORDER BY
    `Ship Mode`,
    Total_Profit DESC;
    
SELECT
    Discount,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY Discount
ORDER BY Discount;

SELECT
    Discount,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY Discount
ORDER BY Discount;

SELECT
    `Ship Mode`,
    ROUND(AVG(DATEDIFF(`Ship Date`, `Order Date`)), 2)
        AS Average_Shipping_Days
FROM superstore
GROUP BY `Ship Mode`
ORDER BY Average_Shipping_Days;

SELECT
    DATEDIFF(`Ship Date`, `Order Date`) AS Shipping_Days,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY DATEDIFF(`Ship Date`, `Order Date`)
ORDER BY Shipping_Days;

SELECT
    Region,
    ROUND(AVG(Discount), 2) AS Average_Discount
FROM superstore
GROUP BY Region
ORDER BY Average_Discount DESC;

SELECT
    Segment,
    ROUND(AVG(Discount), 2) AS Average_Discount
FROM superstore
GROUP BY Segment
ORDER BY Average_Discount DESC;

SELECT
    Segment,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM superstore
GROUP BY Segment
ORDER BY Total_Customers DESC;

SELECT
    Region,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM superstore
GROUP BY Region
ORDER BY Total_Customers DESC;

SELECT
    Category,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM superstore
GROUP BY Category
ORDER BY Total_Customers DESC;

SELECT
    `Ship Mode`,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers
FROM superstore
GROUP BY `Ship Mode`
ORDER BY Total_Customers DESC;

SELECT
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(SUM(Sales) / COUNT(DISTINCT `Customer ID`), 2) AS Average_Sales_Per_Customer
FROM superstore;

SELECT
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(SUM(Profit) / COUNT(DISTINCT `Customer ID`), 2) AS Average_Profit_Per_Customer
FROM superstore;

SELECT
    `Customer Name`,
    SUM(Quantity) AS Total_Quantity
FROM superstore
GROUP BY `Customer Name`
ORDER BY Total_Quantity DESC
LIMIT 10;

SELECT
    `State/Province`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `State/Province`
ORDER BY Total_Profit DESC
LIMIT 10;

SELECT
    `State/Province`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY `State/Province`
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    `State/Province`,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    CASE
        WHEN SUM(Profit) > 0 THEN 'Profit'
        WHEN SUM(Profit) < 0 THEN 'Loss'
        ELSE 'Break Even'
    END AS Profit_Status
FROM superstore
GROUP BY `State/Province`
ORDER BY Total_Profit ASC;

SELECT
    City,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY City
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    City,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY City
ORDER BY Total_Profit DESC
LIMIT 10;

SELECT
    Region,
    ROUND(AVG(Profit), 2) AS Average_Profit
FROM superstore
GROUP BY Region
ORDER BY Average_Profit DESC;

SELECT
    Region,
    ROUND(AVG(Sales), 2) AS Average_Sales
FROM superstore
GROUP BY Region
ORDER BY Average_Sales DESC;

SELECT
    Category,
    `Sub-Category`,
    ROUND(AVG(Profit), 2) AS Average_Profit
FROM superstore
GROUP BY Category, `Sub-Category`
ORDER BY Category, Average_Profit DESC;

SELECT
    `Sub-Category`,
    ROUND(AVG(Discount), 2) AS Average_Discount
FROM superstore
GROUP BY `Sub-Category`
ORDER BY Average_Discount DESC;

SELECT
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY `Sub-Category`
ORDER BY Total_Sales DESC;

SELECT
    `Sub-Category`,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `Sub-Category`
ORDER BY Total_Profit DESC;

SELECT
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY Category, `Sub-Category`
ORDER BY Category, Total_Sales DESC;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY YEAR(`Order Date`), Category
ORDER BY Order_Year, Category;

SELECT
    Category,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY Category
ORDER BY Profit_Margin DESC;

SELECT
    Region,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY Region
ORDER BY Profit_Margin DESC;

SELECT
    Segment,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY Segment
ORDER BY Profit_Margin DESC;

SELECT
    `Ship Mode`,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY `Ship Mode`
ORDER BY Profit_Margin DESC;

SELECT
    `Sub-Category`,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY `Sub-Category`
ORDER BY Profit_Margin DESC;

SELECT
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY `Sub-Category`
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC;

SELECT
    YEAR(`Order Date`) AS Order_Year,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Order_Year;

SELECT
    MONTHNAME(`Order Date`) AS Order_Month,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM superstore
GROUP BY MONTH(`Order Date`), MONTHNAME(`Order Date`)
ORDER BY MONTH(`Order Date`);

SELECT
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY `Product Name`
HAVING SUM(Sales) > 0
ORDER BY Profit_Margin DESC
LIMIT 10;

SELECT
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    ROUND(AVG(Discount) * 100, 2) AS Average_Discount_Percentage,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
FROM superstore;