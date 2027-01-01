# Lesson 2.14: Packages: use other people's work safely

A package is somebody else's dbt project that you can use in yours. packages.yml says which versions are allowed, and package-lock.yml holds the exact one.

## Write it down, and get it

```text
# packages.yml
packages:
  - package: dbt-labs/dbt_utils
    version: [">=1.1.0", "<2.0.0"]

$ dbt deps
```

The quotes around the numbers are needed.

## One line instead of a formula

```sql
-- models/marts/fct_order_lines.sql
select
    {{ dbt_utils.generate_surrogate_key(['order_id', 'product_id']) }} as line_key,
    order_id,
    product_id,
    quantity
from {{ ref('stg_order_items') }}

$ dbt show --select fct_order_lines --limit 3
```

Every macro from a package is called like this: package.macro(...).

## The lock file holds the version

```text
# package-lock.yml
packages:
- package: dbt-labs/dbt_utils
  name: dbt_utils
  version: 1.1.1

$ dbt deps
```

Put package-lock.yml in Git, and leave dbt_packages out.

## Update when you want to

```text
$ dbt deps --upgrade
```

If you change packages.yml, the next dbt deps picks new versions by itself, without --upgrade.

## An update that changes your keys

```text
# packages.yml, the old version
packages:
  - package: dbt-labs/dbt_utils
    version: 0.9.7

-- models/marts/fct_order_lines.sql, with the old name of the macro
select
    {{ dbt_utils.surrogate_key(['order_id', 'product_id']) }} as line_key,
    order_id,
    product_id,
    quantity
from {{ ref('stg_order_items') }}

# change 0.9.7 to 1.4.2, and then
$ dbt deps
$ dbt compile --select fct_order_lines
```

To keep the old keys, set the variable surrogate_key_treat_nulls_as_empty_strings to true in dbt_project.yml.
