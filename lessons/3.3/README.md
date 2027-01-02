# Lesson 3.3: Warn or stop? Limits and saved failures

A failed test stops what comes after it. severity, warn_if, error_if and where decide when that should happen, and store_failures keeps the bad rows.

## Three rows stop the report

```text
# models/staging/staging.yml
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null

$ dbt build
```

The test is right, but a missing courier doesn't change the sales.

## severity: warn

```text
# models/staging/staging.yml
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null:
              config:
                severity: warn

$ dbt build
```

severity has two values, error and warn. error is the default.

## Two limits, and the trap

```text
# models/staging/staging.yml
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null:
              config:
                severity: error
                warn_if: '>0'
                error_if: '>10'

$ dbt test --select stg_orders
```

For two limits, keep severity on error.

## Better than a warning: where

```text
# models/staging/staging.yml
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null:
              config:
                severity: error
                warn_if: '>0'
                error_if: '>10'
                where: "status <> 'pending'"

$ dbt test --select stg_orders
```

where filters the rows before the test looks at them.

## Keep the bad rows

```text
# models/staging/staging.yml
models:
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null:
              config:
                severity: warn
                store_failures: true

$ dbt test --select stg_orders

$ dbt show --inline "select order_id, status, courier from dbt_student_dbt_test__audit.not_null_stg_orders_courier"
```

The schema is your own schema plus _dbt_test__audit. In this course that's dbt_student_dbt_test__audit, yours may have another first part. Every run replaces the table.
