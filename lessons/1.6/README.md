# Lesson 1.6: Your first model, built and checked

A model is one file with one select. dbt builds it where your target points: your own schema while you work, production for your team.

## One file, one select

```sql
-- models/marts/rpt_sales_by_country.sql

select
    c.country_name,
    count(*) as orders,
    sum(o.order_total) as sales
from {{ ref('fct_orders') }} as o
join {{ ref('dim_customers') }} as c
    on c.customer_id = o.customer_id
where o.status <> 'pending'
group by c.country_name
```

The file name becomes the table name. Use ref for every table that dbt builds.

## Why the first build fails

```text
$ dbt build --select rpt_sales_by_country
```

The file exists, but its table was never built in your schema, and you asked for one model only.

## The plus in front of the name

```text
$ dbt build --select +rpt_sales_by_country
```

A plus in front of the name builds everything the model needs first. A plus after the name builds everything that reads from it.

## Success isn't the same as right

```text
$ dbt show --select rpt_sales_by_country
```

Success means the SQL ran. Look at the rows: empty names, doubled names, numbers that make no sense.

## Does the total still match?

```text
$ dbt show --inline "select sum(orders), sum(sales) from {{ ref('rpt_sales_by_country') }}"

$ dbt show --inline "select count(*), sum(order_total) from {{ ref('fct_orders') }} where status <> 'pending'"
```

Compare the total of your report with the table it came from. A join can lose rows or count them twice.

## Your manager looks in production

```text
$ dbt show --inline "select * from northwind_bikes.analytics.rpt_sales_by_country"
```

Snowflake gives the same message for a missing table and for a missing right. Check the schema name first.

## profiles.yml decides where

```text
northwind_bikes:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: myorg-myaccount
      user: BIKES_DBT
      role: BIKES_BUILDER
      warehouse: DBT_WH
      database: NORTHWIND_BIKES
      schema: dbt_student
      private_key_path: /full/path/to/.dbt/dbt_key.p8
    prod:
      type: snowflake
      account: myorg-myaccount
      user: BIKES_DBT
      role: BIKES_BUILDER
      warehouse: DBT_WH
      database: NORTHWIND_BIKES
      schema: analytics
      private_key_path: /full/path/to/.dbt/dbt_key.p8
```

This file isn't in the project. It's in the .dbt folder in your home folder: in VS Code, choose File, then Add Folder to Workspace, to see it on the left. target: dev is what dbt uses when you say nothing. Use your own account and the full path to your key.

## The same model, in production

```text
$ dbt build --target prod --select +rpt_sales_by_country

$ dbt show --inline "select * from northwind_bikes.analytics.rpt_sales_by_country"
```

The flag --target prod uses the prod part of the profile for this one command.
