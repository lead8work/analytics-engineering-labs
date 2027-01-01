# Lesson 2.1: source and ref: how dbt knows the order

Use source for tables that come from outside, and ref for every model that dbt builds. Never type a table name in a model: dbt loses the order, and production can read your own copy.

## source: a table from outside

```sql
-- models/staging/stg_orders.sql
from {{ source('raw', 'orders') }}

# models/staging/sources.yml
sources:
  - name: raw
    tables:
      - name: orders
```

dbt never creates or loads a source table. Another tool does that. But a source can have tests, descriptions and checks for old data.

## ref: a model that dbt builds

```sql
-- models/marts/fct_orders.sql
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id

$ dbt ls --select +fct_orders --resource-type model
```

dbt ls lists, and builds nothing. The plus in front means: and everything before it. --resource-type model leaves out tests and sources.

## A name typed by hand

```text
from northwind_bikes.dbt_student.stg_orders as o

$ dbt ls --select +fct_orders --resource-type model
```

dbt doesn't read your SQL to find table names. Only ref and source make an arrow.

## Production reads your workbench

```text
$ dbt compile --target prod --select fct_orders

-- target/compiled/northwind_bikes/models/marts/fct_orders.sql
from northwind_bikes.dbt_student.stg_orders as o
join NORTHWIND_BIKES.analytics.int_order_totals as t on t.order_id = o.order_id
left join NORTHWIND_BIKES.analytics.stg_payments as p on p.order_id = o.order_id
```

dbt compile writes the finished SQL to the target folder and doesn't run it. Read that file when you don't trust a model.

## Find it, and put ref back

```text
$ grep -rn "northwind_bikes\." models

from {{ ref('stg_orders') }} as o

$ dbt compile --target prod --select fct_orders
```

Use the name of your own database. On Windows, type it in Git Bash.

## A wrong name inside source

```text
from {{ source('raw', 'order') }}

$ dbt parse
```

This message is about your sources file, not about Snowflake. dbt didn't look there yet.
