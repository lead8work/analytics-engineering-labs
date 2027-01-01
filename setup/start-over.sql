-- STOP: this deletes the whole bike shop from Snowflake, with every table that dbt made.
-- It also removes dbt's login. To begin again: files 1, 2 and 3, and after lesson 1.4 also dbt-user.sql. Your files on your computer stay.
use role accountadmin;
drop database if exists northwind_bikes;
drop user if exists bikes_dbt;
drop warehouse if exists dbt_wh;
drop resource monitor if exists dbt_wh_limit;
drop role if exists bikes_loader;
drop role if exists bikes_builder;
drop role if exists bikes_reader;
