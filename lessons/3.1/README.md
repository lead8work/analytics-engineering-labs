# Lesson 3.1: The four built-in tests, in today's format

Four tests come with dbt: unique, not_null, accepted_values and relationships. Each one looks for bad rows. No rows back means the test has passed.

## Two payments, one wrong month

```sql
-- First run setup/5-split-payment.sql in Snowflake

$ dbt run

$ dbt show --select rpt_sales_by_month

$ dbt show --inline "select * from {{ ref('stg_payments') }} where order_id = 34"
```

The file setup/5-split-payment.sql turns one payment of 1,400 into two rows. To go back, run setup/2-raw-data.sql again.

## Where the tests live

```text
# models/marts/marts.yml
models:
  - name: fct_orders
    description: One row per order
    columns:
      - name: order_id
        data_tests: [unique, not_null]
      - name: customer_id
        data_tests:
          - not_null
          - relationships:
              arguments: {to: ref('dim_customers'), field: customer_id}
  - name: dim_customers
    columns:
      - name: customer_id
        data_tests: [unique, not_null]

$ dbt build
```

relationships goes on the column that holds the reference. to is the other table, field is the column there.

## Add up first, then join

```sql
-- models/intermediate/int_order_payments.sql
select
    order_id,
    sum(amount) as amount
from {{ ref('stg_payments') }}
group by order_id

-- models/marts/fct_orders.sql, last line
left join {{ ref('int_order_payments') }} as p on p.order_id = o.order_id

$ dbt build
```

Before every join, ask how many rows can come back for one row on the left.

## The new format, and the empty trap

```text
# models/staging/staging.yml, the old way
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - accepted_values:
              values: ['BikeEx', 'GreenVan']

# today: the list goes under arguments
          - accepted_values:
              arguments:
                values: ['BikeEx', 'GreenVan']

$ dbt test --select stg_orders
```

Without arguments, dbt 1.11 warns and dbt 2 stops. accepted_values doesn't check empty values.

## Test the raw table too

```text
# models/staging/sources.yml
      - name: orders
        columns:
          - name: order_id
            data_tests: [unique, not_null]

$ dbt test --select source:raw.orders
```

A test on a source tells you that the data arrived wrong, before any of your SQL runs.
