-- For lesson 3.7: every raw table gets a column that says when its rows arrived, and the orders are 30 hours late.
-- Run it in a Snowflake worksheet, like the other setup files. To go back, run 2-raw-data.sql again.
use role bikes_loader;
use warehouse dbt_wh;
use schema northwind_bikes.raw;
alter table customers add column if not exists loaded_at timestamp_tz;
alter table products add column if not exists loaded_at timestamp_tz;
alter table orders add column if not exists loaded_at timestamp_tz;
alter table order_items add column if not exists loaded_at timestamp_tz;
alter table payments add column if not exists loaded_at timestamp_tz;
alter table returns add column if not exists loaded_at timestamp_tz;
update customers set loaded_at = dateadd(hour, -2, current_timestamp());
update products set loaded_at = dateadd(day, -40, current_timestamp());
update orders set loaded_at = dateadd(hour, -30, current_timestamp());
update order_items set loaded_at = dateadd(hour, -2, current_timestamp());
update payments set loaded_at = dateadd(hour, -14, current_timestamp());
update returns set loaded_at = dateadd(hour, -2, current_timestamp());
select datediff(hour, max(loaded_at), current_timestamp()) as hours_old from orders;
