# Lesson 2.5: View, table, ephemeral: time and cost, measured

A view saves the question, a table saves the answer, and ephemeral saves nothing: its text goes into the next model. One line in the model decides, and the difference is easy to measure.

## Three models, and nothing chosen

```text
# models/big/big_sources.yml
sources:
  - name: sample
    database: snowflake_sample_data
    schema: tpch_sf100
    tables:
      - name: orders
      - name: lineitem

-- models/big/stg_big_lines.sql
select
    l_orderkey as order_id,
    l_partkey as product_id,
    l_extendedprice * (1 - l_discount) as amount
from {{ source('sample', 'lineitem') }}

-- models/big/int_big_customers.sql
select
    o.o_custkey as customer_id,
    count(distinct l.order_id) as orders,
    count(distinct l.product_id) as products,
    sum(l.amount) as sales
from {{ source('sample', 'orders') }} as o
join {{ ref('stg_big_lines') }} as l
    on l.order_id = o.o_orderkey
group by 1

-- models/big/rpt_big_customers.sql
select
    customer_id,
    orders,
    products,
    sales
from {{ ref('int_big_customers') }}
where orders >= 10

$ dbt build --select big
```

Put the four files into a new folder, models/big. If your Snowflake account has no database called SNOWFLAKE_SAMPLE_DATA, Snowflake's help page on sample data shows the two commands that add it.

## Every question starts from zero

```text
$ dbt show --inline "select count(*) from {{ ref('rpt_big_customers') }}"
```

Your seconds will be a little different from mine. If you ask exactly the same question twice, Snowflake may answer from its memory, so change the question when you measure.

## One line: keep the answer

```sql
-- models/big/rpt_big_customers.sql
{{ config(materialized='table') }}

select
    customer_id,
    orders,
    products,
    sales
from {{ ref('int_big_customers') }}
where orders >= 10

$ dbt build --select big

$ dbt show --inline "select count(*) from {{ ref('rpt_big_customers') }}"
```

The line goes at the top of the model. In the next lessons you'll set it for a whole folder.

## Ephemeral: text inside the next model

```sql
-- models/big/int_big_customers.sql
{{ config(materialized='ephemeral') }}

select
    o.o_custkey as customer_id,
    count(distinct l.order_id) as orders,
    count(distinct l.product_id) as products,
    sum(l.amount) as sales
from {{ source('sample', 'orders') }} as o
join {{ ref('stg_big_lines') }} as l
    on l.order_id = o.o_orderkey
group by 1

$ dbt build --select big

$ dbt compile --select rpt_big_customers
```

dbt 1.11 writes the same code. The name in the code starts with __dbt__cte__.

## The old view is still there

```text
$ dbt show --inline "select table_name, table_type from information_schema.tables where table_schema ilike 'dbt_student' and table_name ilike '%big%'"
```

Run this as one line, and put your own schema in place of dbt_student. To clean up: drop view dbt_student.int_big_customers;
