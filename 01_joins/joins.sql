USE sales;

--  Find top-5 most sold products.
SELECT Name, (SUM(t2.Quantity)) AS 'total_quantity' FROM products t1
JOIN sales t2
ON t1.ProductID = t2.ProductID
GROUP BY t1.Name
ORDER BY `Total Sales` DESC
LIMIT 5;


--  Find sales man who sold most no of products.
SELECT CONCAT(t1.FirstName, " ", t1.LastName) AS 'full_name' , SUM(t2.Quantity) AS 'num_count' FROM employees t1
JOIN sales t2
ON t1.EmployeeID = t2.SalesPersonID
GROUP BY CONCAT(t1.FirstName, " ", t1.LastName)
ORDER BY num_count DESC 
LIMIT 1;

-- Sales man name who has most no of unique customer.
SELECT CONCAT(t1.FirstName, " ", t1.LastName) AS 'full_name', COUNT(DISTINCT(CustomerID)) AS 'unique_customers' FROM employees t1
JOIN sales t2
ON t1.EmployeeID = t2.SalesPersonID
GROUP BY full_name
ORDER BY unique_customers DESC LIMIT 1;


-- q-6: Sales man who has generated most revenue. Show top 5.
SELECT CONCAT(t3.FirstName, " ", t3.LastName) AS 'employee_name', ROUND(SUM(t1.Quantity * t2.Price)) AS 'Total_revenue_each_employee' FROM sales t1
JOIN products t2
ON t1.ProductID = t2.ProductID
JOIN employees t3
ON t1.SalesPersonID = t3.EmployeeID
GROUP BY(CONCAT(t3.FirstName, " ", t3.LastName))
ORDER BY Total_revenue_each_employee DESC
LIMIT 5;


-- Q-7: List all customers who have made more than 10 purchases.
SELECT CONCAT(t1.FirstName, " ", t1.LastName) AS 'customer_name', COUNT(*) AS 'num_purchases' FROM customers t1
JOIN sales t2
ON t1.CustomerID = t2.CustomerID
GROUP BY(CONCAT(t1.FirstName, " ", t1.LastName))
HAVING num_purchases > 10
ORDER BY num_purchases DESC;



-- Q-8 : List all salespeople who have made sales to more than 5 customers.
SELECT CONCAT(t1.FirstName, " ", t1.LastName) AS 'employee_full_name', COUNT(*) AS 'num_sales' FROM employees t1
JOIN sales t2
ON t1.EmployeeID = t2.SalesPersonID
GROUP BY employee_full_name
HAVING num_sales > 5
ORDER BY num_sales DESC;


-- Q-9: List all pairs of customers who have made purchases with the same salesperson.
SELECT DISTINCT t1.CustomerID, t2.CustomerID, t2.SalesPersonID FROM sales t1
JOIN sales t2
ON t1.SalesPersonID = t2.SalesPersonID AND t1.CustomerID != t2.CustomerID



