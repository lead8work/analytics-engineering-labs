-- Run this file first: open it in Snowflake and choose Run all (lesson 0.4). Lesson 1.3 explains every line.
use role accountadmin;

-- a small computer for dbt, and a brake on its cost
create warehouse if not exists dbt_wh
  warehouse_size = xsmall
  auto_suspend = 60
  initially_suspended = true;

create resource monitor if not exists dbt_wh_limit
  with credit_quota = 10 frequency = monthly
  start_timestamp = immediately
  triggers on 100 percent do suspend_immediate;

alter warehouse dbt_wh set resource_monitor = dbt_wh_limit;

-- one database for the bike shop, and three roles
create database if not exists northwind_bikes;

create role if not exists bikes_loader;
create role if not exists bikes_builder;
create role if not exists bikes_reader;

-- all three may use the warehouse and open the database
grant usage on warehouse dbt_wh to role bikes_loader;
grant usage on warehouse dbt_wh to role bikes_builder;
grant usage on warehouse dbt_wh to role bikes_reader;

grant usage on database northwind_bikes to role bikes_loader;
grant usage on database northwind_bikes to role bikes_builder;
grant usage on database northwind_bikes to role bikes_reader;

-- only two of them may create schemas
grant create schema on database northwind_bikes
  to role bikes_loader;
grant create schema on database northwind_bikes
  to role bikes_builder;

-- the admin can step into each role
grant role bikes_loader to role sysadmin;
grant role bikes_builder to role sysadmin;
grant role bikes_reader to role sysadmin;

show roles like 'BIKES%';

-- next: 2-raw-data.sql
