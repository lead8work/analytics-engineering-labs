-- STOP: this deletes the whole bike shop from Snowflake, with every table that dbt made.
-- Your files on your computer stay. Use it only if you want to begin again with file 1.
use role accountadmin;
drop database if exists northwind_bikes;
drop user if exists bikes_dbt;
drop warehouse if exists dbt_wh;
drop resource monitor if exists dbt_wh_limit;
drop role if exists bikes_loader;
drop role if exists bikes_builder;
drop role if exists bikes_reader;
