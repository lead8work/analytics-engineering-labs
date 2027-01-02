-- For lesson 3.1: one customer pays order 34 in two parts, 1000 by card and 400 with a gift card.
-- Run it in a Snowflake worksheet, like the other setup files.
-- To go back, run 2-raw-data.sql again.
use role bikes_loader;
use warehouse dbt_wh;
update northwind_bikes.raw.payments set amount = 1000 where payment_id = 34;
delete from northwind_bikes.raw.payments where payment_id = 38;
insert into northwind_bikes.raw.payments values (38, 34, 400, 'gift card');
select * from northwind_bikes.raw.payments where order_id = 34;
