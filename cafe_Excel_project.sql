CREATE DATABASE sql_project;
use sql_project;


CREATE TABLE cafe_orders (
    order_id VARCHAR(50),
    outlet_name VARCHAR(100),
    city VARCHAR(50),
    order_datetime VARCHAR(50),
    item_name VARCHAR(100),
    quantity VARCHAR(50),
    price VARCHAR(50),
    payment_mode VARCHAR(50),
    customer_name VARCHAR(100),
    rating VARCHAR(50),
    franchise_owner VARCHAR(100)
);


set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ajeys_cafe_franchise_unclean_dataset.csv'
INTO TABLE cafe_orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_rows FROM cafe_orders;

select * from cafe_orders;

-- -------- 1 outlet_name aur city columns ko standardize karo (saari spelling variants ek jaisi karo — jaise "surat", "SURAT", "Ajey Cafe Surat " → "Surat")------------ --
-- standardize outlet_name and city

update cafe_orders
set
    outlet_name = case
        when lower(trim(outlet_name)) like '%surat%' then 'Ajey Cafe - Surat'
        when lower(trim(outlet_name)) like '%bangalore%'
          or lower(trim(outlet_name)) like '%bengaluru%'
          or lower(trim(outlet_name)) like '%banglore%' then 'Ajey Cafe - Bengaluru'
        when lower(trim(outlet_name)) like '%vadodara%'
          or lower(trim(outlet_name)) like '%baroda%' then 'Ajey Cafe - Vadodara'
        when lower(trim(outlet_name)) like '%ahmedabad%'
          or lower(trim(outlet_name)) like '%ahmadabad%' then 'Ajey Cafe - Ahmedabad'
        when lower(trim(outlet_name)) like '%rajkot%' then 'Ajey Cafe - Rajkot'
        when lower(trim(outlet_name)) like '%mumbai%' then 'Ajey Cafe - Mumbai'
        when lower(trim(outlet_name)) like '%pune%' then 'Ajey Cafe - Pune'
        when lower(trim(outlet_name)) like '%delhi%' then 'Ajey Cafe - Delhi'
        else trim(outlet_name)
    end,


    city = case
        when lower(trim(outlet_name)) like '%surat%' then 'Surat'
        when lower(trim(outlet_name)) like '%bangalore%'
          or lower(trim(outlet_name)) like '%bengaluru%'
          or lower(trim(outlet_name)) like '%banglore%' then 'Bengaluru'
        when lower(trim(outlet_name)) like '%vadodara%'
          or lower(trim(outlet_name)) like '%baroda%' then 'Vadodara'
        when lower(trim(outlet_name)) like '%ahmedabad%'
          or lower(trim(outlet_name)) like '%ahmadabad%' then 'Ahmedabad'
        when lower(trim(outlet_name)) like '%rajkot%' then 'Rajkot'
        when lower(trim(outlet_name)) like '%mumbai%' then 'Mumbai'
        when lower(trim(outlet_name)) like '%pune%' then 'Pune'
        when lower(trim(outlet_name)) like '%delhi%' then 'Delhi'
        else trim(city)
    end;


set sql_safe_updates=0;
select * from cafe_orders;


-- ---------Duplicate rows dhundo aur remove karo---------------- --
select  outlet_name,city,order_datetime,item_name,quantity,price,payment_mode,customer_name,rating, franchise_owner from cafe_orders
group by  outlet_name,city,order_datetime,item_name,quantity,price,payment_mode,customer_name,rating, franchise_owner
having count(*)>1;

select count(*) - count(distinct order_id) as total_duplicate_rows from cafe_orders;

select order_id, count(*) as cnt from cafe_orders
group by order_id
having count(*) > 1;

create table cafe_orders_backup as
select * from cafe_orders;


select sum(cnt - 1) as total_duplicate_rows
from (
    select count(*) as cnt
    from cafe_orders
    group by
        order_id,
        outlet_name,
        city,
        order_datetime,
        item_name,
        quantity,
        price,
        payment_mode,
        customer_name,
        rating,
        franchise_owner
    having count(*) > 1
) x;


delete from cafe_orders
where (order_id, outlet_name, city, order_datetime, item_name,
       quantity, price, payment_mode, customer_name, rating,
       franchise_owner) in (
    select order_id, outlet_name, city, order_datetime, item_name,
           quantity, price, payment_mode, customer_name, rating,
           franchise_owner
    from (
        select *,
               row_number() over (
                   partition by order_id, outlet_name, city, order_datetime,
                                item_name, quantity, price, payment_mode,
                                customer_name, rating, franchise_owner
                   order by order_id
               ) as rn
        from cafe_orders
    ) x
    where rn > 1
);
set sql_safe_updates=0;

select * from cafe_orders
where cast(quantity as decimal(10,2))<=0 or cast(price as decimal(10,2)) <= 0 or quantity is null or price is null;

update cafe_orders 
set quantity =abs(quantity),
price=abs(price)
where quantity < 0 or price < 0;

select * from cafe_orders;

UPDATE cafe_orders
SET quantity = NULL
WHERE TRIM(quantity) = '';

UPDATE cafe_orders
SET price = NULL
WHERE TRIM(price) = '';
select * from cafe_orders;

UPDATE cafe_orders
SET order_datetime = CASE

    WHEN order_datetime LIKE '%/%/%'
    THEN DATE_FORMAT(
        STR_TO_DATE(order_datetime, '%d/%m/%Y %H:%i'),
        '%Y-%m-%d %H:%i:%s'
    )

    WHEN order_datetime LIKE '%-%-%:%'
    THEN DATE_FORMAT(
        STR_TO_DATE(order_datetime, '%Y-%m-%d %H:%i:%s'),
        '%Y-%m-%d %H:%i:%s'
    )

    WHEN order_datetime LIKE '%-%-%'
         AND order_datetime LIKE '%:%'
    THEN DATE_FORMAT(
        STR_TO_DATE(order_datetime, '%Y-%m-%d %H:%i'),
        '%Y-%m-%d %H:%i:%s'
    )

    WHEN order_datetime LIKE '%-%-%'
    THEN DATE_FORMAT(
        STR_TO_DATE(order_datetime, '%d-%b-%Y'),
        '%Y-%m-%d %H:%i:%s'
    )

    ELSE NULL
END;

select * from cafe_orders;
set sql_safe_updates=0;

UPDATE cafe_orders
SET customer_name = NULLIF(TRIM(customer_name), '');

UPDATE cafe_orders
SET customer_name = LOWER(customer_name)
WHERE customer_name IS NOT NULL;

update cafe_orders
set customer_name = nullif(trim(customer_name), '');

update cafe_orders
set customer_name = lower(customer_name)
where customer_name is not null;
select * from cafe_orders;


-- ---------- rating column me out-of-range values (0, 6) ko invalid mark karo ye batao ---------- --

update cafe_orders
set rating = null
where rating = 0 or rating = 6;

select rating, count(*) as count
from cafe_orders
group by rating
order by rating;

-- --------------franchise_owner ke spelling variants ko ek naam me merge karo-------------- --


 UPDATE cafe_orders
SET franchise_owner = CASE
    WHEN LOWER(TRIM(franchise_owner)) IN ('ajay shah', 'ajay s.', 'ajay shah ') 
        THEN 'Ajay Shah'
        
    WHEN LOWER(TRIM(franchise_owner)) IN ('rahul patel', 'rahul p.', 'rahul patil')
        THEN 'Rahul Patel'
    ELSE TRIM(franchise_owner)
END;

set sql_safe_updates=0;

-- ----------------- 8 Har outlet (city-wise) ka total revenue nikaalo---------------- --

select * from cafe_orders;
select city, sum(cast(quantity as decimal(10,2))*cast(price as decimal(10,2))) as total_revenue from  cafe_orders
group by city;

-- -------------- Sabse zyada bikne wala item kaun sa hai (overall aur outlet-wise) --------------- --

select outlet_name, item_name, sum(quantity) as total_quantity
from cafe_orders
group by outlet_name, item_name
order by outlet_name, total_quantity desc;

-- --------------10. month-wise / year-wise sales trend---------------- --

#year-wise:
select year(order_datetime) as year,
       sum(quantity * price) as total_sales
from cafe_orders
where order_datetime is not null
group by year(order_datetime)
order by year;

# mont wise
select year(order_datetime) as year,
       month(order_datetime) as month,
       sum(quantity * price) as total_sales
from cafe_orders
where order_datetime is not null
group by year(order_datetime), month(order_datetime)
order by year, month;


-- --------------- 11. payment mode distribution------------------- --


select payment_mode,
       count(*) as total_orders
from cafe_orders
where payment_mode is not null
group by payment_mode
order by total_orders desc;

/*12. average order value (aov) per outlet

AOV = total sales / total orders*/

select outlet_name, round(sum(quantity * price) / count(distinct order_id), 2) as aov from cafe_orders
group by outlet_name
order by aov desc;


-- ------- 13 13. rating aur sales ke beech correlation ---------- --
select
    round(
        (
            avg(rating * (quantity * price)) -
            avg(rating) * avg(quantity * price)
        )
        /
        (
            stddev_pop(rating) * stddev_pop(quantity * price)
        ),
        2
    ) as correlation
from cafe_orders
where rating is not null
  and quantity is not null
  and price is not null;
  
  -- ---------------14. kaunsa outlet sabse zyada profitable/growing hai — year-over-year ------------ --
  
select outlet_name, year(order_datetime) as year, sum(quantity * price) as total_sales from cafe_orders
where order_datetime is not null
group by outlet_name, year(order_datetime)
order by outlet_name, year;

-- ---- year over year -------------- --

with yearly_sales as (
    select outlet_name, year(order_datetime) as year, sum(quantity * price) as total_sales from cafe_orders
    where order_datetime is not null
    group by outlet_name, year(order_datetime)
),
growth as (
    select outlet_name, year, total_sales, lag(total_sales) over (partition by outlet_name order by year ) as previous_sales from yearly_sales )
select outlet_name, year, round(total_sales, 2) as total_sales,
    round(
        ((total_sales - previous_sales) / previous_sales) * 100,2 ) as yoy_growth from growth
where previous_sales is not null
order by yoy_growth desc;


-- ----------- 15. weekday vs weekend sales pattern ---------- --

select
    case
        when dayofweek(order_datetime) in (1, 7) then 'weekend'
        else 'weekday'
    end as day_type,
    sum(quantity * price) as total_sales
from cafe_orders
where order_datetime is not null
group by day_type;


-- ---------  day wise------ --

select
    dayname(order_datetime) as day_name,
    sum(quantity * price) as total_sales
from cafe_orders
where order_datetime is not null
group by dayname(order_datetime), dayofweek(order_datetime)
order by dayofweek(order_datetime);

-- ----------- 16 16. Kaunse items low-rated hain but high-selling — improvement chahiye? --------------- --


select * from cafe_orders;
select item_name, sum(quantity) as total_sold, round(avg(rating), 2) as avg_rating from cafe_orders
where item_name is not null and rating is not null
group by item_name
having avg(rating) < 3
order by total_sold desc;


-- ------------Q17. Customer repeat-purchase pattern find karo. --------------- --

select lower(trim(customer_name)) as customer, count(distinct order_id) as total_orders from cafe_orders
where customer_name is not null
group by customer
having count(distinct order_id) > 1
order by total_orders desc; 

-- --------------16. Window functions use karo — har outlet ka rank by revenue (RANK() OVER (PARTITION BY ... ORDER BY ...))-- ------------

with outlet_revenue as (
    select
        outlet_name,
        city,
        sum(quantity * price) as total_revenue
    from cafe_orders
    group by outlet_name, city
)
select
    outlet_name,
    city,
    total_revenue,
    rank() over (
        partition by city
        order by total_revenue desc
    ) as revenue_rank
from outlet_revenue;


-- -------------17. Month-over-month growth % nikaalo (LAG() window function)-- -----------------------

with monthly_revenue as (
    select
        outlet_name,
        date_format(order_datetime, '%y-%m') as month,
        sum(quantity * price) as total_revenue
    from cafe_orders
    group by
        outlet_name,
        date_format(order_datetime, '%y-%m')
),
revenue_with_previous as (
    select
        outlet_name,
        month,
        total_revenue,
        lag(total_revenue) over (
            partition by outlet_name
            order by month
        ) as previous_month_revenue
    from monthly_revenue
)
select
    outlet_name,
    month,
    total_revenue,
    previous_month_revenue,
    round(
        (total_revenue - previous_month_revenue)
        / nullif(previous_month_revenue, 0) * 100,
        2
    ) as growth_percentage
from revenue_with_previous;


-- --------------18. Subquery/CTE se "outlets jinka revenue average se kam hai" nikaalo-- --------------------

with outlet_revenue as (
    select
        outlet_name,
        sum(quantity * price) as total_revenue
    from cafe_orders
    group by outlet_name
)
select
    outlet_name,
    total_revenue
from outlet_revenue
where total_revenue < (
    select avg(total_revenue)
    from outlet_revenue
);

-- --------------------19. Self-join ya EXISTS use karke repeat customers dhundo-- --------------------
SELECT
    c1.customer_name,
    COUNT(DISTINCT c1.order_id) AS total_orders
FROM cafe_orders c1
WHERE c1.customer_name IS NOT NULL
AND EXISTS (
    SELECT 1
    FROM cafe_orders c2
    WHERE c2.customer_name = c1.customer_name
      AND c2.order_id <> c1.order_id
)
GROUP BY c1.customer_name
ORDER BY total_orders DESC;

-- -------------------- 20. Stored procedure banao jo kisi bhi outlet ka monthly report generate kare -- --------------------
DELIMITER //

CREATE PROCEDURE monthly_outlet_report(
    IN p_outlet_name VARCHAR(100)
)
BEGIN
    SELECT
        outlet_name,
        DATE_FORMAT(order_datetime, '%Y-%m') AS month,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(CAST(quantity AS DECIMAL(10,2))) AS total_quantity,
        SUM(
            CAST(quantity AS DECIMAL(10,2)) *
            CAST(price AS DECIMAL(10,2))
        ) AS total_revenue
    FROM cafe_orders
    WHERE outlet_name = p_outlet_name
    GROUP BY
        outlet_name,
        DATE_FORMAT(order_datetime, '%Y-%m')
    ORDER BY month;
END //
DELIMITER ;
