# Lesson 3.6: Unit tests: check the logic

A unit test runs your SQL on a few made-up rows and compares the result with answers you wrote down. It finds a mistake in the logic that your real data can't show yet.

## The mistake our data can't show

```sql
-- models/marts/fct_discounts.sql
select
    order_id,
    order_total,
    case
        when order_total > 1000 then 10
        when order_total >= 500 then 5
        else 0
    end as discount_percent
from {{ ref('int_order_totals') }}

$ dbt build --select fct_discounts

$ dbt show --inline "select count(*) as orders from {{ ref('fct_discounts') }} where order_total = 1000"
```

The rule says "from 1,000", the SQL says "more than 1,000". No order is exactly 1,000 yet, so no check on the real data can find it.

## Given these rows, expect these answers

```text
# models/marts/discounts.yml
unit_tests:
  - name: discount_limits
    model: fct_discounts
    given:
      - input: ref('int_order_totals')
        rows:
          - {order_id: 1, order_total: 499}
          - {order_id: 2, order_total: 500}
          - {order_id: 3, order_total: 1000}
    expect:
      rows:
        - {order_id: 1, discount_percent: 0}
        - {order_id: 2, discount_percent: 5}
        - {order_id: 3, discount_percent: 10}
```

Pick the values at the edges of the rule: one just below a limit, and one exactly on it.

## The test runs before the table

```text
$ dbt build --select fct_discounts

-- line 5, fixed
        when order_total >= 1000 then 10

$ dbt build --select fct_discounts
```

dbt build runs the unit test first. If it fails, the model and everything after it are skipped.

## The parent must exist, even empty

```text
$ dbt test --select fct_discounts

$ dbt run --select int_order_totals --empty

$ dbt test --select fct_discounts
```

dbt reads the column names from the real parent table, so the parent must exist. Measured on dbt 1.11.17 and 2.0.20. Afterwards, run the parent again without --empty.

## In production, leave them out

```text
$ dbt build --select fct_discounts --exclude-resource-type unit_test
```

The made-up rows never change, so a nightly run would only repeat the same answer. To run only the unit tests: dbt test --select test_type:unit

## A missing column still passes

```text
# one amount is missing
          - {order_id: 1}
          - {order_id: 2, order_total: 500}
          - {order_id: 3, order_total: 1000}

$ dbt test --select fct_discounts
```

Leaving out columns is handy when your model doesn't use them. If the model does use one, write it in every row. Same result on dbt 1.11.17 and 2.0.20.
