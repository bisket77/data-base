create schema Sakila;
-- ----------------------------------------------------
select * from sakila.actor;
-- ----------------------------------------------------
select city_id,city,country_id from sakila.city
where country_id = 44 
order by country_id 
limit 10;


-- ----------------------------------------------------
select * from sakila.city
where city LIKE '%city';

-- ----------------------------------------------------
select Count(*) as  rental_count
from sakila.rental
where return_date between '2005-05-25' and '2005-05-27'
order by return_date ASC    -- ASC ASC = น้อยไปมาก DESC = มากไปน้อย 
limit 5;

select *  from sakila.rental
where return_date between '2005-05-25' and '2005-05-27'
order by return_date ASC    -- ASC ASC = น้อยไปมาก DESC = มากไปน้อย 
limit 5;
-- ----------------------------------------------------
select sum(amount) as Sum_amount
from sakila.payment
where customer_id = 1;
-- ----------------------------------------------------
SELECT COUNT(*) as COUNT_film_text
FROM film_text;
-- ----------------------------------------------------
select * from sakila.customer --  แสดงชื่อทั้งหมด
where  first_name Like "A%A";

select count(*) as first_name --  นับจำนวนชื่อขึ้นต้นลงท้ายด้วย A
from sakila.customer
where  first_name Like 'A%'
or first_name Like '%A';
--- ----------------------------------------------------
select * 
from sakila.film;

SELECT rating,
AVG(length) AS AVG_len
FROM sakila.film
GROUP BY rating  ;
-- ----------------------------------------------------
select * from  sakila.payment;

select customer_id,staff_id,max(amount) as rental_amount
from sakila.payment;

SELECT customer_id,staff_id,max(amount) as rental_amount
FROM sakila.payment
group by customer_id, staff_id 
HAVING max(amount) > 10 -- จะแสดง HAVING เมื่อมีการ Grop by ไปแล้วเป็นการกรองหลัง Greop by
order by staff_id DESC;

