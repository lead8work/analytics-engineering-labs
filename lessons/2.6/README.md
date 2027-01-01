# Lesson 2.6: Snowflake's own kinds: transient and dynamic tables

On Snowflake, dbt makes transient tables: cheaper, but with a smaller safety net. A dynamic table is a table that Snowflake keeps fresh by itself.

## What dbt makes by itself

```text
$ dbt build --select +fct_orders

$ dbt show --inline "select table_name, is_transient from information_schema.tables where table_schema ilike 'dbt_student' and table_name ilike 'fct_orders'"
```

Run the second command as one line, and put your own schema in place of dbt_student.

## One line for the safety copy

```sql
-- models/marts/fct_orders.sql
{{ config(transient=false) }}

select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    o.status,
    t.items,
    t.order_total,
    coalesce(p.amount, 0) as paid
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id

$ dbt build --select fct_orders

$ dbt show --inline "select table_name, is_transient from information_schema.tables where table_schema ilike 'dbt_student' and table_name ilike 'fct_orders'"
```

transient=false costs a little more storage, because Snowflake keeps the old data longer.

## Say how old the data may be

```sql
-- models/marts/rpt_sales_live.sql
{{ config(
    materialized='dynamic_table',
    target_lag='5 minutes',
    snowflake_warehouse='dbt_wh'
) }}

select
    o.ordered_on,
    count(*) as orders
from {{ ref('stg_orders') }} as o
group by 1

$ dbt build --select rpt_sales_live
```

The shortest time that Snowflake allows is one minute.
