# Lesson 3.7: Freshness: how old is the data?

A green run only says that dbt did its job. Freshness tells you how old the data was. You give dbt two limits, and it warns you or stops with an error.

## All green, and a day behind

```sql
-- First run setup/8-late-load.sql in Snowflake

$ dbt build --select +rpt_sales_by_month

$ dbt show --inline "select datediff(hour, max(loaded_at), current_timestamp()) as hours_old from {{ source('raw', 'orders') }}"
```

Before this lesson, run setup/8-late-load.sql in Snowflake. It makes the orders 30 hours old, on any day. To go back, run setup/2-raw-data.sql again.

## Tell dbt the two limits

```text
# models/staging/sources.yml
sources:
  - name: raw
    description: Tables as they arrive from the shop
    config:
      loaded_at_field: loaded_at
      freshness:
        warn_after: {count: 12, period: hour}
        error_after: {count: 24, period: hour}

$ dbt source freshness --select source:raw.orders
```

Use a column that stores the time zone. Without one, dbt assumes UTC.

## One setting, every table

```text
$ dbt source freshness
```

Every table takes the limits from its source, until you say something else for that table.

## A table can have its own limits

```text
# models/staging/sources.yml
      - name: products
        config: {freshness: null}

      - name: payments
        config:
          freshness:
            warn_after: {count: 24, period: hour}
            error_after: {count: 48, period: hour}

$ dbt source freshness
```

A setting on a table wins over the same setting on its source. freshness: null switches the check off for one table.

## New in dbt 2: models too

```text
# models/marts/marts.yml
  - name: fct_orders
    config:
      loaded_at_field: ordered_on::timestamp_tz
      freshness:
        warn_after: {count: 1, period: day}
        error_after: {count: 3, period: day}

$ dbt freshness --select fct_orders
```

dbt freshness is new in dbt 2. On dbt 1.11, use dbt source freshness, which only checks sources.

## A column or a query, never both

```text
    config:
      loaded_at_field: loaded_at
      loaded_at_query: select max(loaded_at) from {{ this }}

$ dbt source freshness
```

loaded_at_query is for a load time that no single column gives you. Both versions refuse the two settings together.
