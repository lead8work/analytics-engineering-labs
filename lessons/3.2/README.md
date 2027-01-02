# Lesson 3.2: Your own tests: one-off and reusable

One question about your data is one SQL file in tests. One rule for many columns is one block in tests/generic, and you use it by its name.

## One question, one file

```sql
-- First run setup/6-typing-mistake.sql in Snowflake
-- tests/paid_in_full.sql
select order_id, order_total, paid
from {{ ref('fct_orders') }}
where status <> 'pending'
  and paid <> order_total

$ dbt test --select paid_in_full

$ dbt show --select paid_in_full
```

The file setup/6-typing-mistake.sql changes the gift card to 40. Run setup/5-split-payment.sql before it. A test returns the bad rows, so write the rule the other way around.

## Write the rule once

```sql
-- tests/generic/at_least.sql
{% test at_least(model, column_name, minimum) %}

select *
from {{ model }}
where {{ column_name }} < {{ minimum }}

{% endtest %}
```

model and column_name are filled in by dbt. Every other name is yours, and its value goes under arguments.

## Use it by its name

```text
# models/staging/staging.yml
models:
  - name: stg_order_items
    columns:
      - name: quantity
        data_tests:
          - at_least: {arguments: {minimum: 1}}
      - name: unit_price
        data_tests:
          - at_least: {arguments: {minimum: 0}}
  - name: stg_payments
    columns:
      - name: amount
        data_tests:
          - at_least: {arguments: {minimum: 0}}

$ dbt test --select test_name:at_least
```

test_name: picks every use of one generic test.
