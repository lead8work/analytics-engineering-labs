-- For lesson 2.2: two tables from our repair partner, with names we would never choose.
-- Run it in a Snowflake worksheet, like the other setup files.
use role bikes_loader;
use warehouse dbt_wh;

create schema if not exists northwind_bikes.partner;

create or replace table northwind_bikes.partner.rpr_tkt_v2_final (repair_id int, order_id int, repaired_on date, cost int);
insert into northwind_bikes.partner.rpr_tkt_v2_final values
  (1, 4, '2026-10-05', 45),
  (2, 11, '2026-11-02', 120),
  (3, 23, '2026-12-04', 30);

-- the quotes keep the big letter inside this name
create or replace table northwind_bikes.partner."bikeReviews" (review_id int, order_id int, stars int);
insert into northwind_bikes.partner."bikeReviews" values
  (1, 2, 5),
  (2, 9, 2),
  (3, 15, 4);

grant usage on schema northwind_bikes.partner to role bikes_builder;
grant select on all tables in schema northwind_bikes.partner to role bikes_builder;
