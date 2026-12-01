-- How many orders are there in each status? Show the biggest group first.
select order_status, count(*) Total_orders  from orders group by order_status order by Total_orders desc;

-- What are the first and last purchase dates in the data?

select MIN(order_purchase_timestamp) ,MAX(order_purchase_timestamp) from orders ;

-- How many different real customers (people) are there?
select count(distinct customer_unique_id) As Total_real_customer from customers  ;

-- How many orders have status 'delivered' but no delivery date?
select order_status ,count(*) As Total_status from orders where order_status = 'delivered' ANd order_delivered_customer_date is null group by order_status;
-- How many products have no category?

select  count(*) As product_wothput_category from products where product_category_name is null ;



-- 6 (canceled orders)
select order_status ,count(order_status) As canceled_orders from orders where order_status = 'canceled'  group by order_status ;

-- 7 (products with a category, using IS NOT NULL)
select product_category_name, count(*) As product_with_category_name from products where product_category_name is Not null group by product_category_name;

-- Q8: How many products have a category?
select count(*) As product_with_category from products where product_category_name is Not null;
-- Q8: How many products are in each category? (biggest first)
select product_category_name , count(*) As Total_products from products where product_category_name is Not null group by product_category_name order by Total_products DESC;