create database supply_chain_db;
USE supply_chain_db;
show databases;
USE supply_chain_db;

SELECT COUNT(*) AS total_records
FROM supply_chain_data;

SELECT * 
FROM supply_chain_data
LIMIT 10;

SELECT COUNT(*) 
FROM supply_chain_data;

select count(distinct warehouse_ID) as Total_Warehouse
from supply_chain_data;

select count(distinct SKU_ID) as Total_Products
from supply_chain_data;

select count(distinct Supplier_ID) as Total_Suppliers
from supply_chain_data;

ALTER TABLE supply_chain_data
RENAME COLUMN `ï»¿Date` TO `Date`;

DESCRIBE supply_chain_data;

select min(date) as First_Date,max(Date) as Last_Date from supply_chain_data;


#which warehouse performs best in terms of sales,revenue,inventory
SELECT
    Warehouse_ID,
    SUM(Units_Sold) AS Total_Units_Sold,
    AVG(Inventory_Level) AS Avg_Inventory,
    SUM(Sales_Revenue) AS Total_Revenue,
    SUM(Gross_Profit) AS Total_Profit
FROM supply_chain_data
GROUP BY Warehouse_ID
ORDER BY Total_Revenue DESC; 

#product performance analysis
#which 10 items have highest sales volume
select  sku_id,sum(units_sold) from 
supply_chain_data
group by sku_id
order by sum(units_sold) Desc limit 10;

#find the top 10 revenue generating products
select sku_id,sum(sales_revenue) 
from supply_chain_data
group by sku_id
order by sum(sales_revenue) desc limit 10;

#which product generates the highest gross profit
select sku_id,sum(gross_profit)
from supply_chain_data
group by sku_id
order by sum(gross_profit) desc limit 1;

#which products have lowest sales volume

select sku_id,sum(units_sold)
from supply_chain_data
group by sku_id
order by sum(units_sold) asc;

#inventory stock analysis
#how many records are classified as low stock or healthy
SELECT
    Stock_status,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT SKU_ID) AS Unique_Products
FROM supply_chain_data
GROUP BY Stock_status;

select * from supply_chain_data;

#Which products experience low stock most frequently
SELECT
    SKU_ID,
    COUNT(*) AS Low_Stock_Records,
    AVG(Inventory_Level) AS Avg_Inventory
FROM supply_chain_data
WHERE Stock_status = 'Low Stock'
GROUP BY SKU_ID
ORDER BY Low_Stock_Records DESC
LIMIT 10;

#Which warehouse has the highest number of low-stock records
SELECT
    Warehouse_ID,
    COUNT(*) AS Low_Stock_Records,
    COUNT(DISTINCT SKU_ID) AS Products_Affected
FROM supply_chain_data
WHERE Stock_status = 'Low Stock'
GROUP BY Warehouse_ID
ORDER BY Low_Stock_Records DESC;

#
SELECT
    SKU_ID,
    Warehouse_ID,
    Inventory_Level,
    Reorder_Point,
    (Reorder_Point - Inventory_Level) AS Stock_Shortage
FROM supply_chain_data
WHERE Inventory_Level <= Reorder_Point
ORDER BY Stock_Shortage DESC
LIMIT 20;

#Which warehouse maintains the highest average inventory
SELECT
    Warehouse_ID,
    AVG(Inventory_Level) AS Avg_Inventory,
    MIN(Inventory_Level) AS Minimum_Inventory,
    MAX(Inventory_Level) AS Maximum_Inventory
FROM supply_chain_data
GROUP BY Warehouse_ID
ORDER BY Avg_Inventory DESC;

#Which suppliers take the longest time to supply products
SELECT
    Supplier_ID,
    AVG(Supplier_Lead_Time_Days) AS Avg_Lead_Time
FROM supply_chain_data
GROUP BY Supplier_ID
ORDER BY Avg_Lead_Time DESC;

#suppliers with the highest recorded order quantities.
SELECT
    Supplier_ID,
    SUM(Order_Quantity) AS Total_Order_Quantity
FROM supply_chain_data
GROUP BY Supplier_ID
ORDER BY Total_Order_Quantity DESC;

#rank suppliers based on their average lead time, from fastest to slowest.
SELECT
    Supplier_ID,
    AVG(Supplier_Lead_Time_Days) AS Avg_Lead_Time,
    RANK() OVER (
        ORDER BY AVG(Supplier_Lead_Time_Days) ASC
    ) AS Supplier_Rank
FROM supply_chain_data
GROUP BY Supplier_ID
ORDER BY Supplier_Rank;

#Classify inventory into different risk levels based on the relationship between Inventory_Level and Reorder_Point.
SELECT
    SKU_ID,
    Warehouse_ID,
    Inventory_Level,
    Reorder_Point,
    CASE
        WHEN Inventory_Level < Reorder_Point * 0.5
            THEN 'Critical Stock'
        WHEN Inventory_Level <= Reorder_Point
            THEN 'Low Stock'
        ELSE 'Sufficient Stock'
    END AS Inventory_Risk
FROM supply_chain_data;

#Identify which products (SKUs) have total sales quantities greater than the average total sales quantity across all products.
SELECT SKU_ID, Units_Sold
FROM supply_chain_data
WHERE Units_Sold > (
    SELECT AVG(Units_Sold)
    FROM supply_chain_data 
);

SELECT
    SKU_ID,
    SUM(Units_Sold) AS Total_Units_Sold
FROM supply_chain_data 
GROUP BY SKU_ID
HAVING SUM(Units_Sold) > (
    SELECT AVG(Product_Total_Sales)
    FROM (
        SELECT
            SKU_ID,
            SUM(Units_Sold) AS Product_Total_Sales
        FROM supply_chain_data 
        GROUP BY SKU_ID
    ) AS Product_Sales
)
;
#Analyze how sales revenue changes month by month to identify sales trends, high-performing months, and low-performing months.

SELECT
    MONTH(Date) AS Sales_Month,
    SUM(Sales_revenue) AS Total_Revenue
FROM supply_chain_data
GROUP BY MONTH(Date)
ORDER BY Total_Revenue DESC;

#Analyze revenue generated by each region to identify high-performing and low-performing regions and understand regional sales performance.
select region,sum(sales_revenue)
from supply_chain_data
group by region
order by sum(sales_revenue) desc;