-- NorthWinddatset: https://relational.fit.cvut.cz/dataset/Northwind
-- Q-1: Rank Employee in terms of revenue generation. Show employee id, first name, revenue, and rank
SELECT 
    t4.EmployeeID,
    t4.FirstName,
    t3.revenue,
    RANK() OVER(ORDER BY t3.revenue DESC) AS ranking
    FROM
    (
        SELECT 
            EmployeeID, 
            SUM(UnitPrice * Quantity) AS revenue
        FROM nw_order_details t1
        JOIN nw_orders t2
        ON t1.OrderID = t2.OrderID
        GROUP BY EmployeeID
    ) t3
JOIN employess t4
ON t3.EmployeeID = t4.EmployeeID ;


-- Q-2: Show All products cumulative sum of units sold each month.

SELECT 
    YEAR(t2.OrderDate) AS year,
    MONTHNAME(t2.OrderDate) AS month,
    t1.ProductID,
    SUM(t1.Quantity) AS units,
    SUM(SUM(t1.Quantity)) OVER(PARTITION BY t1.ProductID
        ORDER BY YEAR(t2.OrderDate), MONTH(t2.OrderDate)
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cum_sum
FROM nw_order_details t1
JOIN nw_orders t2 ON t1.OrderID = t2.OrderID
GROUP BY YEAR(t2.OrderDate), MONTH(t2.OrderDate), MONTHNAME(t2.OrderDate), t1.ProductID
ORDER BY t1.ProductID, YEAR(t2.OrderDate), MONTH(t2.OrderDate);


-- Q-3: Show Percentage of total revenue by each suppliers
SELECT 
    *,
    (rev.revenue / SUM(rev.revenue) OVER(ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING))* 100 AS pct
FROM 
(SELECT 
    t3.CompanyName,
    SUM(t1.Quantity * t1.UnitPrice) AS revenue
FROM nw_order_details t1
JOIN nw_products t2
ON t1.ProductID = t2.ProductID
JOIN nw_suppliers t3
ON t2.SupplierID = t3.SupplierID
GROUP BY t3.CompanyName
) rev;


-- Q-4: Show Percentage of total orders by each suppliers
SELECT t1.SupplierID, t1.CompanyName, COUNT(DISTINCT t3.OrderID) AS orders,
(   COUNT(DISTINCT t3.OrderID) / (SELECT COUNT(DISTINCT OrderID) FROM nw_order_details)) * 100 AS pct FROM nw_suppliers t1
JOIN nw_products t2 
ON t1.SupplierID = t2.SupplierID
JOIN nw_order_details t3 
ON t2.ProductID = t3.ProductID

GROUP BY t1.SupplierID, t1.CompanyName
ORDER BY pct DESC;



-- Q-5:Show All Products Year Wise report of totalQuantity sold, percentage change from last year.
SELECT YEAR(t2.OrderDate) AS year, t1.ProductID, SUM(t1.Quantity) AS quantity_sold,
       (
        (SUM(t1.Quantity) - LAG(SUM(t1.Quantity)) OVER(PARTITION BY t1.ProductID ORDER BY YEAR(t2.OrderDate))) 
        / LAG(SUM(t1.Quantity)) OVER(PARTITION BY t1.ProductID ORDER BY YEAR(t2.OrderDate))
    ) * 100 AS yoy_growth_pct
FROM nw_order_details t1
JOIN nw_orders t2
ON t1.OrderID = t2.OrderID

GROUP BY YEAR(t2.OrderDate),t1.ProductID;



