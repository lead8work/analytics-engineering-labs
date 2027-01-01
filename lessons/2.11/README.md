# Lesson 2.11: Pick what runs: select, tags, plus signs

With --select you build only a part of the project. A plus takes what comes before or after a model. A space means either, a comma without a space means both.

## What can you break?

```text
$ dbt ls --select stg_orders+ --resource-type model
$ dbt ls --select +stg_orders --resource-type model
```

--resource-type model leaves the tests and the sources out of the list.

## With everything it needs

```text
$ dbt build --select +fct_orders
```

The five models are the three staging models, int_order_totals and fct_orders.

## Space or comma

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: table, +tags: daily}

$ dbt ls --select "tag:daily stg_products+" --resource-type model
$ dbt ls --select "tag:daily,stg_products+" --resource-type model
```

Put the selection in quotes. We tested the same commands in PowerShell on Windows, and the lists are the same.

## Comma and space

```text
$ dbt ls --select "tag:daily, stg_products+" --resource-type model
```

dbt 1.11 warns that 'tag:daily,' doesn't match anything, and then it takes only the second part.

## Leave something out

```text
$ dbt ls --select stg_orders+ --exclude fct_orders --resource-type model
```

Write --exclude fct_orders+ to leave out the table and everything after it.

## An old habit

```text
$ dbt build --model fct_orders
$ dbt build --select fct_orders
```

--models, with an s, still works in dbt 2.0.20. But write --select, it works everywhere.
