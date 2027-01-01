# Lesson 2.12: Jinja and macros without the headache

Jinja is what stands in the curly brackets. dbt fills it in, and Snowflake only gets plain SQL. A macro is a formula that you write once and use in many files.

## Write the formula once

```sql
-- macros/without_tax.sql
{% macro without_tax(column, rate=0.21) %}
    round({{ column }} / (1 + {{ rate }}), 2)
{% endmacro %}
```

One file can hold many macros. dbt finds each one by its name, and you don't have to import anything.

## Use it, and look at the SQL

```sql
-- models/marts/rpt_sales_by_month.sql
select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales,
    {{ without_tax('sum(order_total)') }} as sales_without_tax
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1

$ dbt compile --select rpt_sales_by_month
```

Another rate goes behind the column: {{ without_tax('sum(order_total)', 0.10) }}.

## One change, and every report follows

```sql
-- macros/without_tax.sql
{% macro without_tax(column, rate=0.25) %}
    round({{ column }} / (1 + {{ rate }}), 2)
{% endmacro %}

$ dbt compile --select rpt_sales_by_month
```

The rate in the macro is only the normal value. A report that passes its own rate keeps it.

## Forget the quotes

```sql
-- the same line, with the mistake
    {{ without_tax(order_total) }} as sales_without_tax

$ dbt compile --select rpt_sales_by_month
```

Inside curly brackets, never write more curly brackets. They'd end up in your SQL as they are.

## A comment that isn't one

```sql
-- models/marts/dim_customers.sql, with the mistake in the last line
select
    c.customer_id,
    c.customer_name,
    n.country_name
from {{ ref('stg_customers') }} as c
left join {{ ref('countries') }} as n on n.country_code = c.country_code
-- left join {{ ref('stg_regions') }} as r on r.country_code = c.country_code

$ dbt parse

-- the last line, as dbt ignores it
{# left join {{ ref('stg_regions') }} as r on r.country_code = c.country_code #}

$ dbt parse
```

The same is true for /* */. dbt reads what's inside.
