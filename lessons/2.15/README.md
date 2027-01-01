# Lesson 2.15: Packages from Git and from your own disk

Your own package is a folder with a dbt_project.yml and macros or models. Use local while you build it, and Git when other people need it too.

## A folder on your computer

```text
# our_macros/dbt_project.yml
name: our_macros
version: '1.0.0'

# packages.yml in your project
packages:
  - local: ../our_macros

$ dbt deps
```

On Windows too, write the path with normal slashes: ../our_macros.

## Use it, and change it

```sql
-- models/marts/rpt_sales_by_month.sql
select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales,
    {{ our_macros.without_tax('sum(order_total)') }} as sales_without_tax
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1

$ dbt compile --select rpt_sales_by_month
```

dbt deps puts a link into dbt_packages. The files stay in your folder.

## On another computer, it stops

```text
# packages.yml, on your colleague's computer
packages:
  - local: ../our_macros

$ dbt deps
```

The message is from dbt 2. dbt 1.11 stops too, and says that it can't find dbt_project.yml.

## From Git, it works for everybody

```text
# packages.yml
packages:
  - git: "https://github.com/lead8work/analytics-engineering-labs.git"
    revision: main
    subdirectory: labs/2.15-our-macros

$ dbt deps
```

This package is real. You can use it, it's in the labs of this course.

## Your turn

Open [the lab](../../labs/2.15-our-macros/README.md).
