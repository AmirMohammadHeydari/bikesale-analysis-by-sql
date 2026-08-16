use BikeSale


drop table if exists production.produrable

create table production.produrable (
stor_id tinyint ,
product_id int,
durability_ int
)

-- cte1: calculate total sold quantity and sales period for each product in each store
-- cte2: calculate the  daily sales speed
-- cte3: calculate the current stock quantity for each product in each stors
--calculate durability and sort the results by durability

;with cte as (select o.store_id, oi.product_id , datediff(day,min(order_date),max(order_date))+1 T,sum(oi.quantity) sum_Q from sales.orders o 
left join sales.order_items oi on o.order_id= oi.order_id
group by o.store_id, oi.product_id), cte2 as(
select *, cast(cast(sum_Q as decimal(8,3))/T as decimal(8,3)) daly_speed_of_order   from cte),cte3 as(
select*  from cte2 
outer apply (select quantity from production.stocks st where st.store_id = cte2.store_id and
st.product_id = cte2.product_id) qu
)
insert into production.produrable
select store_id,product_id, floor(quantity/daly_speed_of_order) durability_ from cte3 where floor(quantity/daly_speed_of_order) is not null order by durability_


-- validation if number of rows of this two query are equal this table is valid
select * from production.produrable

select distinct stor_id , product_id , count(*)over() from production.produrable

-- final resultsselect * from production.produrable order by durability_
select * from production.produrable order by durability_ , stor_id ,product_id