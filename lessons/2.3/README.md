# Lesson 2.3: Staging, intermediate, marts: a clean layout

Staging tidies one raw table, intermediate holds the pieces that several reports need, marts answer one question. Every rule gets one home.

## One file that does everything

```sql
-- models/marts/rpt_country_overview.sql
with customers as (
    select
        customer_id,
        trim(customer_name) as customer_name,
        upper(country_code) as country_code
    from {{ source('raw', 'customers') }}
),

orders as (
    select
        order_id,
        customer_id,
        ordered_on,
        status
    from {{ source('raw', 'orders') }}
),

order_items as (
    select
        order_id,
        quantity * unit_price as line_total
    from {{ source('raw', 'order_items') }}
),

order_totals as (
    select
        order_id,
        sum(line_total) as order_total
    from order_items
    group by order_id
),

returned as (
    select
        order_id,
        lower(trim(reason)) as return_reason
    from {{ source('raw', 'returns') }}
),

countries as (
    select
        country_code,
        country_name
    from {{ ref('countries') }}
)

select
    n.country_name,
    count(*) as orders,
    sum(t.order_total) as sales,
    count(r.order_id) as returned_orders
from orders as o
join order_totals as t on t.order_id = o.order_id
join customers as c on c.customer_id = o.customer_id
join countries as n on n.country_code = c.country_code
left join returned as r on r.order_id = o.order_id
group by n.country_name
```

This is the model to take apart. Copy it into models/marts/rpt_country_overview.sql.

## Two reports, two totals

```text
$ dbt show --inline "select sum(orders), sum(sales) from {{ ref('rpt_country_overview') }}"

$ dbt show --inline "select sum(orders), sum(sales) from {{ ref('rpt_sales_by_month') }}"
```

Build both reports first: dbt build --select +rpt_country_overview +rpt_sales_by_month. Two reports about the same thing should have the same total.

## Staging: one table, made tidy

```sql
-- models/staging/stg_returns.sql
select
    return_id,
    order_id,
    lower(trim(reason)) as return_reason
from {{ source('raw', 'returns') }}
```

Staging renames, changes types and does simple math. No sums over many rows, and no joins. It's the only layer that uses source.

## Intermediate: a rule with one home

```sql
-- models/intermediate/int_paid_orders.sql
select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    t.order_total
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t
    on t.order_id = o.order_id
where o.status <> 'pending'
```

If you copy the same lines into a second report, they belong in an intermediate model.

## Marts: only the question is left

```sql
-- models/marts/rpt_country_overview.sql
select
    c.country_name,
    count(*) as orders,
    sum(o.order_total) as sales,
    count(r.order_id) as returned_orders
from {{ ref('int_paid_orders') }} as o
join {{ ref('dim_customers') }} as c
    on c.customer_id = o.customer_id
left join {{ ref('stg_returns') }} as r
    on r.order_id = o.order_id
group by c.country_name

$ dbt build --select +rpt_country_overview

$ dbt show --inline "select sum(orders), sum(sales) from {{ ref('rpt_country_overview') }}"
```

Compare the total before and after you take a model apart.
