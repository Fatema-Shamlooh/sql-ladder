--62) Which employee made which sale? Join the `employees` table onto the `transactions` table by `employee_id`.
-- You only need to include the employee's first/last name from `employees`.
select e.firstname ,e.lastname ,t.order_id, t.customer
from employees as e join transactions as t
on e.ID = t.employee_id

--63) What is the name of the employee who made the most in sales? 
--Find this answer by doing a join as in the previous problem. Your resulting query will be difficult 
--for someone else to read.
SELECT  e.firstname,  e.lastname, 
    SUM(t.unit_price * t.quantity) AS total_sales_revenue
FROM employees AS e
JOIN transactions AS t ON e.id = t.employee_id
GROUP BY e.id, e.firstname, e.lastname
ORDER BY total_sales_revenue DESC
LIMIT 1

--64) Solve the previous problem by joining `employees` onto the `trans_by_employee` view.
SELECT e.firstname, e.lastname, v.total_cost AS total_sales_revenue
FROM employees AS e
JOIN trans_by_employee AS v ON e.id = v.employee_id
ORDER BY total_sales_revenue DESC
LIMIT 1

--65) Next, the company will try to give bonuses based on performance. Show all employees who've made more in sales
-- than 1.5 times their salary.
SELECT e.firstname, e.lastname, e.salary,  v.total_cost AS total_sales
FROM employees AS e
JOIN trans_by_employee AS v ON e.id = v.employee_id
WHERE v.total_cost > (1.5 * e.salary)

--66) Do we have potentially erroneous rows? Find all transactions which occurred _before_ the employee was even hired!
-- (Make sure each transaction only occupies one row).
SELECT  t.order_id,t.customer,t.orderdate, e.firstname, e.lastname, e.startdate
FROM transactions AS t
JOIN employees AS e ON t.employee_id = e.ID
WHERE t.orderdate < e.startdate
GROUP BY t.order_id

--67) Among all transactions that occurred from 2015 to 2019, create a table that is the monthly revenue of our company versus the total trading volume of Yum! in that month. Format the columns nicely. (Hint: look at the views) That is, a sample row of your result might look like this:
--| year | month |-- company_revenue | yum_trade_volume |
--|------|-------|-----------------|------------------|
--| 2017 |    03 |--        $100,000 |      125,000,000 |
--* _Hint:_ You don't need any `WHERE` statements here. You can get the right answer simply by changing what kind of join you do!
SELECT 
    c.year,
    c.month,
    c.revenue AS company_revenue,
    y.total_volume AS yum_trade_volume
FROM 
    (
        SELECT 
            strftime('%Y', orderdate) AS year,
            strftime('%m', orderdate) AS month,-
            SUM(unit_price * quantity) AS revenue
        FROM transactions
        GROUP BY year, month
    ) AS c
INNER JOIN 
    (
        SELECT 
            strftime('%Y', date) AS year,
            strftime('%m', date) AS month,
            SUM(volume) AS total_volume
        FROM yum
        GROUP BY year, month
    ) AS y 
ON c.year = y.year AND c.month = y.month
ORDER BY c.year, c.month;