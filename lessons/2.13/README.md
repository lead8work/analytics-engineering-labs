# Lesson 2.13: Variables and loops

A variable is a value that you set once and use in many files. A loop writes the same line once for every item in a list. Use loop.last to leave out the last comma.

## Set it once, use it everywhere

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: table}
vars:
  first_day: '2026-10-01'

-- models/marts/rpt_sales_by_month.sql
select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
  and ordered_on >= '{{ var('first_day') }}'
group by 1

$ dbt show --select rpt_sales_by_month
```

The variable stands in vars:, a new part at the end of dbt_project.yml.

## Another value, for one run

```text
$ dbt show --select rpt_sales_by_month --vars "first_day: 2026-09-01"
```

dbt show runs your SQL in Snowflake and prints the rows. It saves nothing. dbt build changes the real table. This command works the same in PowerShell on Windows.

## A name that doesn't exist

```sql
-- models/marts/rpt_sales_by_month.sql, with the wrong name
select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
  and ordered_on >= '{{ var('start_day') }}'
group by 1

$ dbt compile --select rpt_sales_by_month
```

dbt 1.11 and dbt 2 give the same message: Required var 'start_day' not found.

## One line becomes three

```sql
-- models/marts/rpt_orders_by_month.sql
select
    date_trunc('month', ordered_on) as sales_month,
    {% for s in ['shipped', 'pending', 'returned'] %}
    count_if(status = '{{ s }}') as {{ s }},
    {% endfor %}
from {{ ref('fct_orders') }}
group by 1

$ dbt compile --select rpt_orders_by_month
```

Tested on Snowflake on 1 January 2027.

## Here it stops your build

```sql
-- models/marts/rpt_sold_orders.sql
select order_id, status, order_total
from {{ ref('fct_orders') }}
where status in (
    {% for s in ['shipped', 'returned'] %}
    '{{ s }}',
    {% endfor %}
)

$ dbt build --select rpt_sold_orders
```

The same comma also stops a group by.

## A comma, but not after the last

```sql
-- models/marts/rpt_sold_orders.sql
select order_id, status, order_total
from {{ ref('fct_orders') }}
where status in (
    {% for s in ['shipped', 'returned'] %}
    '{{ s }}'{% if not loop.last %},{% endif %}
    {% endfor %}
)

$ dbt build --select rpt_sold_orders
```

loop.last is true only in the last round. There is a loop.first too.
