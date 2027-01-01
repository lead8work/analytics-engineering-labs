# Lesson 2.4: Marts that stay clean, and loops that break the chain

All arrows in a dbt project point one way. If two models read each other, or a model reads itself, dbt builds nothing. Move the extra work into a model that reads both.

## Ana counts the orders

```sql
-- models/marts/dim_customers.sql
select
    c.customer_id,
    c.customer_name,
    n.country_name,
    count(o.order_id) as orders
from {{ ref('stg_customers') }} as c
left join {{ ref('countries') }} as n on n.country_code = c.country_code
left join {{ ref('fct_orders') }} as o on o.customer_id = c.customer_id
group by all
```

On its own, this change works. group by all is Snowflake's short way to group by every column that isn't a count or a sum.

## Ben adds the country

```sql
-- models/marts/fct_orders.sql
select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    o.status,
    t.items,
    t.order_total,
    coalesce(p.amount, 0) as paid,
    c.country_name
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id
join {{ ref('dim_customers') }} as c on c.customer_id = o.customer_id

$ dbt build
```

Use dbt build without a selection to see both sides of the loop, with file and line.

## Both answers, no loop

```sql
-- models/marts/rpt_customer_orders.sql
select
    c.customer_name,
    c.country_name,
    count(o.order_id) as orders
from {{ ref('dim_customers') }} as c
left join {{ ref('fct_orders') }} as o
    on o.customer_id = c.customer_id
group by all

$ dbt build --select +rpt_customer_orders
```

Two useful changes can be wrong together. That's why a pull request gets its own build.

## A model that needs itself

```sql
-- models/marts/fct_new_orders.sql
select *
from {{ ref('stg_orders') }}
where ordered_on > (
    select max(ordered_on) from {{ this }}
)

$ dbt parse
```

dbt parse only checks the project. On its very first run, the table of this model doesn't exist yet. Chapter 4 shows how to handle that.
