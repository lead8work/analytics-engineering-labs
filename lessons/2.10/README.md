# Lesson 2.10: Seeds and full refresh

dbt seed loads small CSV files into Snowflake. New rows need nothing special. When the columns change, run dbt seed --full-refresh.

## A new row fits

```text
# seeds/countries.csv
country_code,country_name
ES,Spain
US,United States
FR,France
DE,Germany
CZ,Czechia
IT,Italy
PT,Portugal

$ dbt seed
```

Models use a seed with ref, like any other model: {{ ref('countries') }}.

## A new column doesn't

```text
# seeds/countries.csv, with the new column
country_code,country_name,region
ES,Spain,Europe
US,United States,America
FR,France,Europe
DE,Germany,Europe
CZ,Czechia,Europe
IT,Italy,Europe
PT,Portugal,Europe

$ dbt seed
```

Look for the hint at the end of the error: dbt 2 compares the old and the new columns for you.

## Full refresh makes a new table

```text
$ dbt seed --full-refresh
$ dbt show --select countries --limit 3
```

For a seed, dbt show reads the table in Snowflake. For a model, it runs your SQL.

## The zero is gone

```text
# seeds/shops.csv
shop_id,city,postcode
1,Barcelona,08001
2,Madrid,28013
3,Paris,75001

$ dbt seed --select shops --full-refresh
$ dbt show --select shops
```

The same thing happens to phone numbers and article numbers that start with a zero.

## Tell dbt that it's text

```text
# dbt_project.yml
name: northwind_bikes
version: '1.0'
profile: northwind_bikes
models:
  northwind_bikes:
    staging: {+materialized: view}
    marts: {+materialized: table}
seeds:
  northwind_bikes:
    shops:
      +column_types: {postcode: varchar}

$ dbt seed --select shops --full-refresh
$ dbt show --select shops
```

seeds: is a new part at the end of the file, next to models:, not inside it.
