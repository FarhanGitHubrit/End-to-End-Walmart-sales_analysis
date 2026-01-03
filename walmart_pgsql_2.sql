SELECT * FROM walmart;

--DROP TABLE walmart;

SELECT COUNT(*) FROM walmart;

SELECT DISTINCT payment_method FROM walmart;

SELECT payment_method, COUNT(*)
FROM walmart
GROUP BY payment_method;

SELECT COUNT(DISTINCT branch)
from walmart;



-- Business Problem
-- Q1 find different payment method and number of transaction, and number of quantity sold
SELECT payment_method, COUNT(*) AS no_of_payment, SUM(quantity) AS no_of_qty_sold
FROM walmart
GROUP BY payment_method;


--Q2 identify the highest rated category in each branch displaying the branch, category, avg rating
SELECT * FROM
(
	SELECT branch,category,AVG(rating) AS avg_rating, 
	RANK() OVER(PARTITION BY branch ORDER BY AVG(rating) DESC) AS rank
	FROM walmart
	GROUP BY branch, category
)
WHERE rank = 1

-- Q3 identify the busiest day for each branch based on number of transactions 

SELECT * FROM
(
SELECT
	branch, TO_CHAR(TO_DATE(date, 'DD/MM/YY'), 'Day') AS day_name,
	COUNT(*) AS no_transactions,
	RANK() OVER(PARTITION BY branch ORDER BY COUNT(*)DESC) AS rank
FROM walmart 
GROUP BY branch, day_name
)
WHERE rank = 1


-- Q4 calculate the total quantity of items sold per payment method. list payment method and total quantity
SELECT 
	payment_method, SUM(quantity) AS total_qty
FROM walmart 
GROUP BY payment_method


-- Q5 determine the avg, min and max rating of products for each city
SELECT 
	city, category,
	MIN(rating) AS min_rating,
	MAX(rating) AS max_rating, 
	AVG(rating) AS avg_rating
FROM walmart
GROUP BY city, category 


-- Q6 calculate the total profit for each category by considering total profit  
-- as (unitprice * quantity * profit margin) list category and total profit in highest to lowest profit
SELECT
	category,
	SUM(total) AS total_revenue,
	SUM(total * profit_margin) AS profit
FROM walmart
GROUP BY category;


-- Q7 determine the most common payment method for each branch and display the branch and their preferred payment name
WITH cte AS
	(SELECT 
		branch, payment_method,
		COUNT(*) as total_transaction,
		RANK() OVER(PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank
FROM walmart
GROUP BY branch, payment_method
)
SELECT * FROM cte
WHERE rank = 1


-- Q8 categorize the sales into 3 groups morning, afternoon and evening and find each shift and number of invoices
SELECT branch, 
CASE 
		WHEN EXTRACT(HOUR FROM(TIME::TIME)) < 12 THEN 'Morning'
		WHEN EXTRACT(HOUR FROM(TIME::TIME)) BETWEEN 12 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END day_time,
	COUNT(*)
FROM walmart
GROUP BY branch, day_time
ORDER BY branch, COUNT(*) DESC