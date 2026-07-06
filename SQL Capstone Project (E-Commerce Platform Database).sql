-- SQL CAPSTONE PROJECT (E-COMMERCE PLATFORM)
-- Project Topic : E-commerce Platform Database

-- PHASE 1 : DATABASE SETUP & BASIC COMMANDS

-- 1. Schema Design
create database EcomDB;
use EcomDB;

-- a) customers table
create table customers(
customer_id int primary key,
customer_name varchar(50) not null,
email varchar(50) unique,
city varchar(30)
);

-- b) products table
create table products(
product_id int primary key,
product_name varchar(50) not null,
category varchar(30),
price int,
stock_quantity int
);

-- c) orders table
create table orders(
order_id int primary key,
customer_id int,
product_id int,
quantity int,
order_date date,
foreign key (customer_id) references customers(customer_id),
foreign key (product_id) references products(product_id)
);

-- 2. Data Insertion
-- 5 customers
insert into customers values
(1, 'Rahul Sharma', 'rahul.sharma@gmail.com', 'Mumbai'),
(2, 'Priya Patel', 'priya.patel@gmail.com', 'Surat'),
(3, 'Amit Verma', 'amit.verma@gmail.com', 'Delhi'),
(4, 'Sneha Iyer', 'sneha.iyer@gmail.com', 'Bangalore'),
(5, 'Karan Mehta', 'karan.mehta@gmail.com', 'Ahmedabad');

-- 6 products (1 extra with no orders, used in delete query)
insert into products values
(101, 'Laptop', 'Electronics', 55000, 20),
(102, 'Smartphone', 'Electronics', 25000, 35),
(103, 'Office Chair', 'Furniture', 4500, 15),
(104, 'Study Table', 'Furniture', 6000, 10),
(105, 'T-Shirt', 'Apparel', 800, 50),
(106, 'Desk Lamp', 'Furniture', 1200, 25);

-- 8 orders (customer 1, 2 and 3 have multiple orders)
insert into orders values
(1001, 1, 101, 1, '2026-01-05'),
(1002, 1, 105, 2, '2026-01-10'),
(1003, 2, 102, 1, '2026-01-12'),
(1004, 3, 103, 2, '2026-01-15'),
(1005, 3, 104, 1, '2026-01-18'),
(1006, 4, 102, 1, '2026-01-20'),
(1007, 5, 105, 3, '2026-01-22'),
(1008, 2, 101, 1, '2026-01-25');
 
 select * from customers;
 select * from products;
 select * from orders;
 
 -- Basic Queries
 -- 1. Fetch all orders made by a specific customer
select * from orders where customer_id = 1;
select * from orders where customer_id = 2;
select * from orders where customer_id = 3;
select * from orders where customer_id = 4;
select * from orders where customer_id = 5;
select * from orders where customer_id = 6;
select * from orders where customer_id = 7;
select * from orders where customer_id = 8;

-- 2. Update stock_quantity after an order is placed (order 1001 -> product 101)
update products set stock_quantity = stock_quantity - 1 where product_id = 101;
select * from products where product_id = 101;

-- 3. Delete a product that has never been ordered (subquery)
set SQL_SAFE_UPDATES = 0;
delete from products where product_id not in (select product_id from orders);
select * from products;


-- PHASE 2 : INTERMEDIATE QUERIES & AGGREGATIONS
-- 1. The Comprehensive Invoice
select
    o.order_id as Order_ID,
    c.customer_name as Customer_Name,
    p.product_name as Product_Name,
    o.quantity as Quantity_Ordered,
    (o.quantity * p.price) as Total_Price
from orders o
inner join customers c on o.customer_id = c.customer_id
inner join products p on o.product_id = p.product_id;
 
create view customer_spending as
select
    c.customer_id,
    c.customer_name,
    ifnull(sum(o.quantity * p.price), 0) as total_spent
from customers c
left join orders o on c.customer_id = o.customer_id
left join products p on o.product_id = p.product_id
group by c.customer_id, c.customer_name;

-- 2. Customer Spending (highest to lowest)

select customer_name as Customer_Name,total_spent as Total_Spending from customer_spending order by Total_Spending desc;

-- 3. Top Selling Product (highest total quantity sold)
select p.product_name as Product_Name,sum(o.quantity) as Total_Quantity_Sold from products p
inner join orders o on p.product_id = o.product_id
group by p.product_id, p.product_name
order by Total_Quantity_Sold desc LIMIT 1;

-- 4. Customers who spent more than average spending
select customer_name as Customer_Name, total_spent as Total_Spending from customer_spending
where total_spent > (select avg(total_spent) from customer_spending);


-- PHASE 3 : ADVANCED CONCEPTS (WINDOW FUNCTIONS & INDEXING)
-- 1. Rank products within each category by price (High to Low)
select product_id,product_name,category,price,
row_number() over (partition by category order by price desc) as row_num,
rank() over (partition by category order by price desc) as price_rank,
dense_rank() over (partition by category order by price desc) as price_dense_rank from products;

-- 2. Running Total for a specific customer (customer_id = 3)
select o.order_id,o.order_date,(o.quantity * p.price) as order_amount,sum(o.quantity * p.price) over (order by o.order_date) as running_total from orders o
inner join products p on o.product_id = p.product_id
where o.customer_id = 3
order by o.order_date;

-- 3. Indexing for Performance
create index idx_order_date on orders(order_date);
 
-- If the orders table grows very large (like lakhs of rows), searching by order_date without an index means MySQL has to check every 
-- single row one by one, which is slow. With an index on order_date, MySQL can find matching rows much faster, without scanning the whole 
-- table every time.


-- PHASE 4 : PROGRAMMABILITY (STORED PROCEDURES & TRIGGERS)

-- 1. Automated Audit Trail (Trigger)
create table order_audit (
audit_id int  auto_increment primary key,
order_id int,
action_time datetime,
action_message varchar(200)
);
 
DELIMITER //
create trigger trg_after_order_insert
after insert on orders
for each row
begin
    insert into order_audit (order_id, action_time, action_message)
    values (new.order_id, now(), concat('New order placed successfully, Order ID: ', new.order_id));
end //
DELIMITER ;
 
-- Testing the trigger
insert into orders values(1009, 4, 103, 1, '2026-01-28');
select * from orders;
select * from order_audit;
 
-- 2. Inventory Checkout (Stored Procedure)

DELIMITER //
create procedure PlaceOrder(
in p_customer_id int,
in p_product_id int,
in p_quantity int,
out p_message varchar(200)
)
begin
     declare v_stock int;
     declare v_new_order_id int;
     
     start transaction;
-- a) Check if the stock_quantity is sufficient
select stock_quantity into v_stock from products where product_id = p_product_id; if v_stock >= p_quantity then

-- b) If yes, insert the order, reduce the product stock, and COMMIT
select ifnull(max(order_id), 0) + 1 into v_new_order_id from orders;
insert into orders values (v_new_order_id, p_customer_id, p_product_id, p_quantity, curdate());

update products
set stock_quantity = stock_quantity - p_quantity
where product_id = p_product_id;

set p_message = 'Success: Order placed successfully.';
commit;
else
     set p_message = 'Error: Not enough stock available for this order.';
        rollback;
    end if;
end //
DELIMITER ;
-- test 1: customer 2 orders 2 smartphones(102)
call PlaceOrder(2, 102, 2, @response);
select @response;
select * from orders;
select * from products where product_id = 102;

-- test 2: not enough stock (product 105, order 500)
call PlaceOrder(1, 105, 500, @response);
select @response;


-- PHASE 5 : SECURITY & USER PERMISSIONS

-- 1. Create a new MySQL user
create user 'junior_analyst'@'localhost' identified by 'Analyst@123';

-- 2. Grant SELECT (read-only) on products and customers
grant select on EcomDB.products to 'junior_analyst'@'localhost';
grant select on EcomDB.customers to 'junior_analyst'@'localhost';

show grants for 'junior_analyst'@'localhost';

-- 3. Revoke SELECT on customers table
revoke select on EcomDB.customers from 'junior_analyst'@'localhost';

show grants for 'junior_analyst'@'localhost';






