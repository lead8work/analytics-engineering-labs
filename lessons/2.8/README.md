# Lesson 2.8: Schemas and names: where your tables land

By default, dbt adds the schema setting to the end of your own schema. That keeps developers apart. One small macro gives production the short name.

## The strange long name

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: table, +schema: marketing}

$ dbt build
```

The staging models have no schema setting, so they stay in dbt_student.

## One file switches it on

```sql
-- macros/generate_schema_name.sql
{% macro generate_schema_name(custom_schema_name, node) %}
    {{ generate_schema_name_for_env(custom_schema_name, node) }}
{% endmacro %}

$ dbt build
```

The long name ends with _for_env. env is short for environment: dev, prod, and so on.

## The same build, for production

```text
$ dbt build --target prod
```

Your profiles.yml needs a second target with the name prod. Lesson 1.5 shows the file.

## Two folders, one name

```text
$ dbt parse
```

Names that work: rpt_sales_by_month for everybody, rpt_finance_sales_by_month for finance.
