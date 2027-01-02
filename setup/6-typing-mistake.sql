-- For lessons 3.2 and 3.3: run 5-split-payment.sql first. Somebody in the shop types 40 instead of 400 for the gift card of order 34.
-- Run it in a Snowflake worksheet, like the other setup files. To go back, run 2-raw-data.sql again.
use role bikes_loader;
use warehouse dbt_wh;
update northwind_bikes.raw.payments set amount = 40 where payment_id = 38;
select * from northwind_bikes.raw.payments where order_id = 34;
