# Lesson 1.3: Safe Snowflake roles from day one

Before dbt connects to Snowflake, it gets a role that can do its job and nothing more. The three setup files are in the setup folder of the code.

## A small warehouse, with a brake

```sql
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
```

The warehouse stops after 60 seconds with nothing to do. The monitor stops it when 10 credits are used in a month.

## Three empty roles

```sql
-- one database for the bike shop, and three roles
create database if not exists northwind_bikes;

create role if not exists bikes_loader;
create role if not exists bikes_builder;
create role if not exists bikes_reader;
```

A new role can do nothing. Add only what each job needs.

## Everybody gets in the front door

```sql
-- all three may use the warehouse and open the database
grant usage on warehouse dbt_wh to role bikes_loader;
grant usage on warehouse dbt_wh to role bikes_builder;
grant usage on warehouse dbt_wh to role bikes_reader;

grant usage on database northwind_bikes to role bikes_loader;
grant usage on database northwind_bikes to role bikes_builder;
grant usage on database northwind_bikes to role bikes_reader;
```

Usage lets a role in. It doesn't let it read a table.

## Two roles may create

```sql
-- only two of them may create schemas
grant create schema on database northwind_bikes
  to role bikes_loader;
grant create schema on database northwind_bikes
  to role bikes_builder;

-- the admin can step into each role
grant role bikes_loader to role sysadmin;
grant role bikes_builder to role sysadmin;
grant role bikes_reader to role sysadmin;
```

The loader and the builder make their own schemas. sysadmin gets all three roles, so the admins can look after them.

## The builder may read the raw tables

```sql
-- the builder may read the raw tables, today's and tomorrow's
grant usage on schema northwind_bikes.raw
  to role bikes_builder;
grant select on all tables in schema northwind_bikes.raw
  to role bikes_builder;
grant select on future tables in schema northwind_bikes.raw
  to role bikes_builder;
```

All tables means the tables that exist now. Future tables means the ones that come later. You need both. Run this as the admin.

## Test it: read, yes. Delete, no.

```sql
-- can the builder read the orders?
use secondary roles none;
use role bikes_builder;
use warehouse dbt_wh;
select status, count(*) as orders
from northwind_bikes.raw.orders
group by status
order by status;

-- can the builder delete them?
delete from northwind_bikes.raw.orders;
```

Turn off secondary roles before you test, or the rights of your other roles hide the answer.

## The reader doesn't see raw tables

```sql
-- can the reader see them?
use role bikes_reader;
select count(*) from northwind_bikes.raw.orders;
```

Snowflake doesn't tell this role if the table exists.

## At work: what can dbt do?

```sql
-- what can the builder do?
use role accountadmin;
show grants to role bikes_builder;
```

One command answers the question: what can this role do?
