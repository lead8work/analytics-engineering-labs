# Lesson 2.7: Settings that win and settings that lose

You can write a setting for a whole folder, for one model in its yml file, or in the model itself. The closest one wins. Only a few settings, like tags, are added up.

## One folder, two answers

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: view}

$ dbt build --select rpt_sales_by_month rpt_sales_by_product
```

To see the same result, first put the line {{ config(materialized='table') }} at the top of rpt_sales_by_month.sql.

## Look closer to the model

```sql
-- models/marts/rpt_sales_by_month.sql
select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1

$ dbt build --select rpt_sales_by_month
```

When a setting doesn't work, open the model first, then the yml file, then the project file.

## A name that fits no folder

```text
# dbt_project.yml, with the mistake
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    mart: {+materialized: table}

$ dbt parse
```

The names under models follow your folders: project name, folder, and folders inside it.

## Tags add up

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: table, +tags: daily}

-- models/marts/rpt_sales_by_month.sql
{{ config(tags='sales') }}

select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1

$ dbt ls --select rpt_sales_by_month --output json --output-keys tags
```

Hooks, which run before or after a model, are added up too.

## The plus sign stays in one file

```text
# models/marts/marts.yml, the new part at the end, with the mistake
  - name: rpt_sales_by_month
    config:
      +materialized: view

$ dbt parse

# the same part, without the plus
  - name: rpt_sales_by_month
    config:
      materialized: view

$ dbt parse
```

The plus belongs only into dbt_project.yml.

## Ask dbt who won

```sql
-- models/marts/rpt_sales_by_month.sql, with its own line again
{{ config(materialized='view') }}

select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1

$ dbt ls --select config.materialized:view
```

The list also works for other settings, for example config.schema:marketing.
