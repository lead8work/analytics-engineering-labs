# Lesson 1.2: What dbt does, on one real report

Two teams had two rules for a sale, so they got two numbers. One dbt model holds the rule, and both reports read from it.

## The query from finance

```sql
select
    date_trunc('month', o.ordered_on) as sales_month,
    sum(i.quantity * i.unit_price) as sales
from northwind_bikes.raw.orders as o
join northwind_bikes.raw.order_items as i on i.order_id = o.order_id
where o.status <> 'pending'
group by 1
order by 1
```

Pending orders are left out, because nobody has paid for them yet. November: 4,660.

## The query from the shop

```sql
select
    date_trunc('month', o.ordered_on) as sales_month,
    sum(i.quantity * i.unit_price) as sales
from northwind_bikes.raw.orders as o
join northwind_bikes.raw.order_items as i on i.order_id = o.order_id
group by 1
order by 1
```

The where line is missing, so three pending orders are counted too. November: 6,813.

## Ask first, then write one model

```sql
-- a sale = an order that is not pending
select
    order_id,
    ordered_on,
    order_total
from {{ ref('fct_orders') }}
where status <> 'pending'
```

Agree on the rule with the people who use the number. Write it as a sentence on top of the file models/marts/fct_sales.sql.

## The report doesn't own the rule

```sql
select
    date_trunc('month', ordered_on) as sales_month,
    sum(order_total) as sales
from {{ ref('fct_sales') }}
group by 1
order by 1
```

ref takes the name of a model, and dbt finds the table. This is rpt_finance.sql. rpt_shop.sql reads from the same model.

## dbt builds them in the right order

```text
$ dbt build --select fct_sales+

  fct_sales
  rpt_shop
  rpt_finance

$ dbt show --select rpt_shop
```

The plus sign means: and everything that reads from it. dbt gets the order from ref.

## At work: the rule changes

```sql
-- a sale = an order that was shipped and kept
select
    order_id,
    ordered_on,
    order_total
from {{ ref('fct_orders') }}
where status = 'shipped'
```

Returned orders don't count any more. One line changes, and after the build both reports show 3,934 for November.
