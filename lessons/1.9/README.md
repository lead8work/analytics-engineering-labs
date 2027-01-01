# Lesson 1.9: dbt on your computer, or in the cloud?

Your code is in GitHub and your tables are in Snowflake, wherever dbt runs. Moving to the cloud only moves the place where dbt runs. A job there normally reads main, so a fix counts only after the merge.

## On your computer

```text
$ which dbt

$ ls ~/.dbt
```

On Windows, type these commands in Git Bash (lesson 1.1). You may see more files in this folder, that's fine. Never put it in Git.

## On the dbt platform

```text
# dbt's own page about its editor in the browser
https://docs.getdbt.com/docs/platform/studio-ide/develop-in-studio
```

The picture is from dbt's own page. You don't need an account for this lesson.

## What you get, and what it costs

```text
# The plans, with today's prices
https://www.getdbt.com/pricing
```

Prices and limits as dbt showed them on January 1, 2027. They change, so look at getdbt.com/pricing.

## Saved on your laptop

```text
join {{ ref('fct_orders') }} as o on o.order_id = i.order_id
where o.status = 'shipped'

$ git status
```

Without this rule, the returned and the pending orders count too. On our practice data, City bike goes from 16 items to 13.

## What the job reads

```text
# The same file on GitHub, in main
sum(i.quantity * i.unit_price) as sales
from {{ ref('stg_order_items') }} as i
join {{ ref('stg_products') }} as p on p.product_id = i.product_id
group by p.product_name
```

By default, a job copies your project from the main branch before every run. A team can choose another branch for a job. Then that's the branch to look at.

## Push it, and get it merged

```text
$ git switch -c shipped_products

$ git commit -am "Count shipped products only"

$ git push -u origin shipped_products
```

Branch, commit, push, pull request: the same way as in lesson 1.5. The commands are the same on a Mac and on Windows.

## Now the job can see it

```text
# The same file on GitHub, in main, after the merge
join {{ ref('fct_orders') }} as o on o.order_id = i.order_id
where o.status = 'shipped'
group by p.product_name
```

Ask one question when a cloud job shows old numbers: is the change in main?
