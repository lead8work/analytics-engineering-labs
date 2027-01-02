-- For lesson 3.4: an order arrives from customer 99, and there is no customer 99.
-- Run it in a Snowflake worksheet, like the other setup files. To go back, run 2-raw-data.sql again.
use role bikes_loader;
use warehouse dbt_wh;
delete from northwind_bikes.raw.orders where order_id = 41;
delete from northwind_bikes.raw.order_items where order_id = 41;
delete from northwind_bikes.raw.payments where order_id = 41;
insert into northwind_bikes.raw.orders values (41, 99, '2026-11-28', 'shipped', 'BikeEx', '2026-11-28 16:00:00');
insert into northwind_bikes.raw.order_items values (901, 41, 1, 1, 480);
insert into northwind_bikes.raw.payments values (41, 41, 480, 'card');
select * from northwind_bikes.raw.orders where order_id = 41;
