# Lesson 2.9: build, run, test, show, seed

dbt run builds models. dbt test checks tables that are already there. dbt build does both, one model at a time, and stops before a wrong table reaches the next one.

## dbt run says success

```sql
-- models/marts/fct_orders.sql, with the mistake in line 10
select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    o.status,
    t.items,
    t.order_total,
    coalesce(p.amount, 0) as paid
from {{ ref('stg_orders') }} as o
join {{ ref('stg_order_items') }} as i on i.order_id = o.order_id
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id

$ dbt run
```

The extra line is the join with stg_order_items. That table has one row per item, not one per order.

## The test comes too late

```text
$ dbt test
```

The number in the message counts order numbers that appear more than once, not rows.

## dbt build stops in time

```text
$ dbt build
```

Only models that come after the failed test are skipped. Everything else is still built.

## Look before you build

```sql
-- models/marts/fct_orders.sql, without the extra join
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

$ dbt show --select fct_orders --limit 3
```

--limit changes how many rows you get.

## The table is still broken

```text
$ dbt show --inline "select count(*) as orders from {{ ref('fct_orders') }}"
```

ref in a question like this points to the table or view that was built last.

## Everything green again

```text
$ dbt build
```

1 seed, 10 models and 6 tests make 17.
