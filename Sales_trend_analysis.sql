
/* =========================================================================================================================================
	Sales Time Trend Analysis
===========================================================================================================================================*/


-- Total Orders
select count(distinct order_number) as total_orders
from fact_sales;


-- monthly order volume
select DATE_FORMAT(order_date, '%M-%Y') AS Month_Year, count(distinct order_number) as order_volume
from fact_sales
group by year(order_date), month(order_date), DATE_FORMAT(order_date, '%M-%Y')
order by year(order_date), month(order_date);


-- total revenue
select sum(sales_amount) as total_revenue
from fact_sales;

/*--------------------------------------------------------------------------------------------------------------------------------------------
	Monthly Revenue
--------------------------------------------------------------------------------------------------------------------------------------------*/

select 
	date_format(order_date, '%b') as month, year(order_date) as year, count(distinct order_number) as total_orders,
	sum(sales_amount) as revenue
from fact_sales
group by year(order_date), date_format(order_date, '%b'), month(order_date)
order by year(order_date), month(order_date);

-- montly revenue for 2022
select 
	date_format(order_date, '%b') as month, 
	sum(sales_amount) as revenue
from fact_sales
where year(order_date) = 2022
group by date_format(order_date, '%b'), month(order_date)
order by month(order_date);

-- montly revenue for 2023
select 
	date_format(order_date, '%b') as month, 
	sum(sales_amount) as revenue
from fact_sales
where year(order_date) = 2023
group by date_format(order_date, '%b'), month(order_date)
order by month(order_date);

-- montly revenue for 2024
select 
	date_format(order_date, '%b') as month, 
	sum(sales_amount) as revenue
from fact_sales
where year(order_date) = 2024
group by date_format(order_date, '%b'), month(order_date)
order by month(order_date);

-- montly revenue for 2025
select 
	date_format(order_date, '%b') as month, 
	sum(sales_amount) as revenue
from fact_sales
where year(order_date) = 2025
group by date_format(order_date, '%b'), month(order_date)
order by month(order_date);

/*--------------------------------------------------------------------------------------------------------------------------------------------
	Montly Cummulative revenue
--------------------------------------------------------------------------------------------------------------------------------------------*/

with total_sales as (select 
						year(order_date) as year, month(order_date) as month,
						sum(sales_amount) as revenue
					from fact_sales
					group by year(order_date),month(order_date)
					order by year(order_date), month(order_date))

select *, sum(revenue) over(partition by year order by year, month) as cummulative_revenue
from total_sales; 


/*--------------------------------------------------------------------------------------------------------------------------------------------
	Month on Month Grwowth
--------------------------------------------------------------------------------------------------------------------------------------------*/

with total_sales as (select 
						year(order_date) as year, month(order_date) as month,
						sum(sales_amount) as revenue
					from fact_sales
					group by year(order_date),month(order_date)
					order by year(order_date), month(order_date)),

	 revenue_change as (select 
							year, 
							month, 
							revenue, 
							lag(revenue) over(order by year, month) as prev_rev
						from total_sales)    
select 
	year, 
    month, 
    revenue, 
    revenue - prev_rev as revenue_change,
    concat(round((revenue - prev_rev)*100/prev_rev, 2), '%')  as revenue_growth_percent
from revenue_change;


/*--------------------------------------------------------------------------------------------------------------------------------------------
	Best & Worst Performing Months
--------------------------------------------------------------------------------------------------------------------------------------------*/

-- best performing month
select 
	date_format(order_date, '%b') as month, year(order_date) as year, count(distinct order_number) as total_orders,
	sum(sales_amount) as revenue
from fact_sales
group by year(order_date), date_format(order_date, '%b'), month(order_date)
order by 4 desc
Limit 1;

-- worst performing month
select 
	date_format(order_date, '%b') as month, year(order_date) as year, count(distinct order_number) as total_orders,
	sum(sales_amount) as revenue
from fact_sales
group by year(order_date), date_format(order_date, '%b'), month(order_date)
order by 4 
Limit 1;

/*--------------------------------------------------------------------------------------------------------------------------------------------
	Seasonal Pattern Detection
--------------------------------------------------------------------------------------------------------------------------------------------*/

select 
	date_format(order_date, '%b') as month, count(distinct order_number) as total_orders,
	sum(sales_amount) as revenue
from fact_sales
group by date_format(order_date, '%b'), month(order_date)
order by month(order_date);