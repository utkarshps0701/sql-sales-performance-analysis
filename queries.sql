-- 0. number of orders placed
SELECT COUNT(Order_ID) AS total_orders
FROM sales_data;



-- 1. most sold categories and sub-categories of products
-- A. categories
SELECT Category, SUM(Quantity) AS Qty_Sold
FROM sales_data
GROUP BY Category
ORDER BY Qty_Sold DESC;

-- B. sub-categories
WITH totals AS(
               SELECT SUM(Quantity) as grand_total
               FROM sales_data
               )
SELECT 
      Sub_Category, 
      SUM(Quantity) AS Qty_Sold,
      ROUND(SUM(Quantity) * 100/ grand_total, 2) AS percentage_contribution
FROM sales_data, totals
GROUP BY Sub_Category, grand_total
ORDER BY Qty_Sold DESC;



-- 2. top regions (state, city) that provided highest revenues
-- A. states
SELECT State, SUM(Amount) AS revenue
FROM sales_data
GROUP BY State
ORDER BY revenue DESC;

-- B. cities
WITH total AS (
               SELECT SUM(Amount) AS total_revenue
               FROM sales_data
               )
SELECT 
     City, 
     SUM(Amount) AS revenue,
     ROUND(SUM(Amount)*100/total_revenue, 2) AS percentage_contribution
FROM sales_data, total
GROUP BY City, total_revenue
ORDER BY revenue DESC;



-- 3. Revenue contribution by different sub-category of products
SELECT 
      Sub_Category, 
      SUM(Amount) AS total_revenue,
       ROUND(SUM(Amount)*100/SUM(SUM(Amount)) OVER(), 2) AS contribution_percentage
FROM sales_data
GROUP BY Sub_Category
ORDER BY contribution_percentage DESC;



-- 4. Profit contribution by sub-category
WITH total AS
			(SELECT SUM(Profit) AS total_profit
            FROM sales_data
            )
SELECT 
      Sub_Category, 
      SUM(Profit) AS total_profit,
      ROUND(SUM(Profit) * 100 / total_profit, 2) AS percentage_contribution
FROM sales_data, total
GROUP BY Sub_Category, total_profit
ORDER BY total_profit DESC;



-- 5. top most profitable regions(city, state)
-- A. cities
SELECT City, SUM(Profit) AS total_profit
FROM sales_data
GROUP BY City
ORDER BY total_profit DESC
LIMIT 5;

-- B. states
WITH total AS (
               SELECT SUM(Profit) AS total_profit
               FROM sales_data
               )
SELECT 
	 State, 
     SUM(Profit) AS total_profit,
     ROUND(SUM(Profit) * 100 / total_profit, 2) AS percentage_contribution
FROM sales_data, total
GROUP BY State, total_profit
ORDER BY percentage_contribution DESC;




-- 6. avearge profit per order by state
SELECT State, AVG(Profit) AS avg_profit
FROM sales_data
GROUP BY State
ORDER BY avg_profit DESC;



-- 7. Payment Mode Preference
SELECT PaymentMode, COUNT(Order_ID) AS no_of_payments
FROM sales_data
GROUP BY PaymentMode
ORDER BY no_of_payments DESC;



-- 8. Order Distribution by State and Cities
-- A. cities
WITH total AS(
              SELECT COUNT(Order_ID) AS total_orders
              FROM sales_data
              )
SELECT 
      City, 
	  COUNT(Order_ID) AS no_of_orders,
      COUNT(Order_ID)*100/total_orders AS percentage_contribution
FROM sales_data, total
GROUP BY City, total_orders
ORDER BY no_of_orders DESC
LIMIT 5;

-- B. states
WITH total AS(
              SELECT COUNT(Order_ID) AS total_orders
              FROM sales_data
              )
SELECT 
      State, 
	  COUNT(Order_ID) AS no_of_orders,
      COUNT(Order_ID)*100/total_orders AS percentage_contribution
FROM sales_data, total
GROUP BY State, total_orders
ORDER BY no_of_orders DESC;


-- 9. Customer order frequency distribution
WITH customer_orders AS(
		                SELECT 
							  CustomerName, 
                              COUNT(Order_ID) AS no_of_orders
                        FROM sales_data
                        GROUP BY CustomerName
                        )
SELECT 
      no_of_orders,
      COUNT(CustomerName) AS no_of_customers
FROM customer_orders
GROUP BY no_of_orders
ORDER BY no_of_orders;
      


-- 10. latest order of each customer:
SELECT*
FROM(
     SELECT CustomerName, Order_Date AS last_order_on,
	 ROW_NUMBER() OVER (PARTITION BY CustomerName ORDER BY Order_Date DESC) as rn
     FROM sales_data
     )t
WHERE rn=1
;



-- 11. top customers by State
SELECT*
FROM(
     SELECT
     CustomerName, State, SUM(Amount) AS total_sales,
     ROW_NUMBER() OVER (PARTITION BY State ORDER BY SUM(Amount) DESC) as rn
     FROM sales_data
     GROUP BY CustomerName, State
     )t
WHERE rn<=3;

      
      
-- 12. Customer Concentration, Revenue & Profit Contribution by State (nested aggregation used)
SELECT 
      State,
	  ROUND(COUNT(DISTINCT CustomerName) * 100 / SUM(COUNT(DISTINCT CustomerName)) OVER(), 2) AS customer_percentage,
      ROUND(SUM(Amount) * 100 / SUM(SUM(Amount)) OVER(), 2) AS revenue_percentage,
      ROUND(SUM(Profit) * 100 / SUM(SUM(Profit)) OVER(), 2) AS profit_percentage
FROM sales_data
GROUP BY State;