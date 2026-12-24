
--CUSTOMER TABLE
create table Customers(
	customer_id int primary key,
	first_name varchar(50),
	last_name varchar(50),
	email varchar(70) unique,
	city varchar(50),
	state varchar(50),
	signup_date date
);

--EMPLOYEE TABLE
create table Employees(
	employee_id int primary key,
	employee_name varchar(50),
	job_title varchar(50),
	manager_id int,
	salary int,
	hire_date date
);

--ORDERS TABLE
create table Orders(
	order_id int primary key,
	customer_id int,
	employee_id int,
	order_date timestamp,
	delivery_date date,
	status varchar(20)
);

--ORDERS ITEM TABLE
create table order_items(
	item_id int primary key,
	order_id int,
	product_id int,
	quantity int,
	unit_price int
);


--PAYMENT TABLE
create table Payments(
	payment_id int primary key,
	order_id int,
	payment_method varchar(50),
	amount int,
	payment_date date
);

--PRODUCT TABLE
create table products(
	product_id int primary key,
	product_name varchar(50),
	category_id int,
	price int,
	stock_quantity int
);

--CATEGORY TABLE
create table Categories(
	category_id int primary key,
	category_name varchar(50)
);


--Level 1: Basics

--1. Show all customers from Pune.
select * from
Customers
where city='Pune';

--2. List products priced above 1000, most expensive first.
select product_name, price as Expensive from
Products
where price> 1000
order by price desc;

--3. Find the 5 most recent orders.
select * from Orders
order by order_date desc 
limit 5;

--4. List the different payment methods.
select distinct payment_method
from Payments;

--Level 2: Aggregate functions

--5. Count the orders in each status.
select status, count(*) as total_orders
from Orders
group by status;

--6. Find the average, minimum and maximum product price per category.
select 
	category_id,
	round(avg(price),2) as avg_price,
	min(price) as minimum_price,
	max(price) as maximum_price
from Products
group by category_id;

--using join
select 
	p.category_id,
	c.category_name,
	round(avg(p.price),2) as avg_price,
	min(p.price) as minimum_price,
	max(p.price) as maximum_price
from Products p
join 
Categories c
on c.category_id=p.category_id
group by p.category_id, c.category_name
order by category_id;

--7. Find the total amount collected by each payment method.
select payment_method, sum(amount)
from payments
group by payment_method;

--8. Which cities have more than 10 customers? (HAVING)
select city, count(*) as total_customers
from Customers
group by city
having count(*)>10
order by total_customers desc;

-- Level 3: Joins

--9. Show each order with the customer's full name.
select
	c.customer_id,
	concat(c.first_name,' ',c.last_name) as customer_name,
	o.order_id,
	o.status
from Orders o
join
Customers c 
on c.customer_id=o.customer_id
order by c.customer_id;

--10. Find the revenue per category, counting delivered orders only.
select c.category_name,
	sum(oi.quantity * oi.unit_price) as revenue
	from Categories c
join products p on p.category_id=c.category_id
join order_items oi on oi.product_id=p.product_id
join orders o on o.order_id=oi.order_id
where status='Delivered'
group by Category_name
order by revenue desc;

--11. Which customers never placed an order? (LEFT JOIN)
select
	c.customer_id,
	c.first_name,
	c.last_name,
	c.city
from Customers c
left join
Orders o
on c.customer_id=o.customer_id
where o.order_id is null
order by c.customer_id;

--12. Which products were never sold?
select 	
	p.product_id,
	p.product_name
from Products p
left join
order_items oi
on p.product_id=oi.product_id
where oi.product_id is null;

--13. Show each employee with their manager's name. (self join)
select
	e.employee_name as emp_name,
	m.employee_name as manager_name
from Employees e
left join
Employees m
on e.manager_id=m.employee_id
order by e.employee_id;

--Level 4: Date and time

--14. Count orders per month.
SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month;

--15. Compare revenue for 2024, 2025 and 2026.
select
	extract(Year from order_date) as year,
	count(*) as total_revenue
from Orders
group by extract(Year from order_date)
order by year;

select 
	extract(Year from o.delivery_date) as year,
	sum(oi.quantity * oi.unit_price) as revenue
from Orders o
join 
order_items oi
on o.order_id=oi.order_id
where o.status='Delivered'
group by extract(Year from o.delivery_date)
order by year;

--16. Find the average number of delivery days.
select 
	round(avg(delivery_date - order_date::date),2) as avg_delivery_days
from Orders;

--17. Which weekday and which hour get the most orders?
--Busiest week
select
	to_char(order_date,'FMday') as weekday,
	count(*) as total_orders
from Orders
group by to_char(order_date,'FMday')
order by total_orders desc;

--busiest hour
select
	extract(hour from order_date) as hour,
	count(*) as total_orders
from Orders
group by extract(hour from order_date)
order by total_orders;
	
--18. Find customers who ordered within 30 days of signing up.
select
	c.first_name,
	c.last_name,
	c.signup_date,
	o.order_date
from Customers c
join 
Orders o
on c.customer_id=o.customer_id
where o.order_date::date - signup_date between 0 and 30
order by c.customer_id;

--Level 5: Subqueries, CASE and window functions

--19. Find products priced above the average price.
select
	product_name,price
from Products
where price>(select avg(price)from products)
order by price desc;

--20. Label customers Gold, Silver or Bronze by total spending. (CASE)
select
	c.customer_id,
	c.first_name,
	c.last_name,
	coalesce(oi.quantity * unit_price) as total_spent,
	case
	when sum(oi.quantity * unit_price)>=25000 then 'Gold'
	when sum(oi.quantity * unit_price)>=15000 then 'Silver'
	else 'Bronze'
	end as customer_level
from Customers c
left join Orders o on o.customer_id=c.customer_id and o.status='Delivered'
left join order_items oi on oi.order_id=oi.order_id
group by c.customer_id, oi.quantity, oi.unit_price
order by total_spent desc;

--21. Rank the top 3 products in each category by quantity sold.
with product_sales as (
	select p.category_id, p.product_name, sum(oi.quantity) as qty_sold
	from products p
	join order_items oi on oi.product_id=p.product_id
	join orders o on o.order_id=oi.order_id
	where o.status='Delivered'
	group by p.category_id, p.product_id, p.product_name
),
ranked as(
	select *, rank() over(partition by category_id order by qty_sold) as rnk
	from product_sales
)
select c.category_name, r.product_name, r.qty_sold, r.rnk
from ranked r
join categories c on c.category_id=r.category_id
where r.rnk<=3
order by c.category_name, r.rnk;

--22. Show monthly revenue with a running total.
with monthly as(
	select to_char(o.order_date,'YYYY-MM') as order_month,
	sum(oi.quantity * oi.unit_price) as revenue
	from Orders o
	join order_items oi on oi.order_id=o.order_id
	where o.status='Delivered'
	group by to_char(o.order_date,'YYYY-MM')
)
select order_month, revenue,
	sum(revenue) as total_running
from monthly
group by order_month, revenue
order by order_month;

--23. Find the number of days between each customer's orders. (LAG)
select *, order_date::date - lag(order_date::date) over(partition by customer_id order by customer_id) as days
from Orders
order by customer_id, order_date;

--24. Use a CTE to find the top 10 customers by spending.
with spending as (
	select o.customer_id,
	sum(oi.quantity * oi.unit_price) as total_spent
	from Orders o
	join order_items oi on oi.order_id=o.order_id
	where o.status='Delivered'
	group by o.customer_id
)
select c.first_name, c.last_name, s.total_spent
from spending s
join Customers c on c.customer_id=s.customer_id
order by s.total_spent desc
limit 10;


select * from Employees;
select * from Customers;
select * from Orders;
select * from order_items;
select * from products;
select * from Categories;
select * from Payments;

