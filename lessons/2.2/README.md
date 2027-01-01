# Lesson 2.2: Sources in real life: odd names, missing tables

Give every source table a name that people can read, and let identifier hold the real one. After every new source, run dbt show once: parse and compile don't check that the table is there.

## identifier: the real name

```text
# models/staging/sources.yml
  - name: partner
    tables:
      - name: repairs
        identifier: RPR_TKT_V2_FINAL

$ dbt show --inline "select * from {{ source('partner', 'repairs') }}"
```

Run setup/4-partner-tables.sql in a Snowflake worksheet first. Without identifier, dbt takes the name as the real table name.

## Why Snowflake can't find it

```text
      - name: reviews
        identifier: bikeReviews

$ dbt show --inline "select * from {{ source('partner', 'reviews') }}"
```

Snowflake turns every name without quotes into big letters, so bikeReviews becomes BIKEREVIEWS.

## Quotes for one odd name

```text
      - name: reviews
        identifier: bikeReviews
        quoting:
          identifier: true

$ dbt show --inline "select * from {{ source('partner', 'reviews') }}"
```

On Snowflake, dbt leaves names without quotes. Turn quoting on for the one table that needs it, not for the whole project.

## parse and compile don't check

```text
      - name: warranties

$ dbt parse

$ dbt compile --inline "select * from {{ source('partner', 'warranties') }}"

$ dbt show --inline "select * from {{ source('partner', 'warranties') }}"
```

Snowflake gives the same message for a missing table and for a missing right. If the table is there, check the rights of your role.

## Who reads this table?

```text
$ dbt ls --select source:raw.orders+ --resource-type model

$ dbt ls --select source:raw.orders+1 --resource-type model
```

+ at the end means: and everything after it. +1 means: one step only. --resource-type model leaves the tests out of the list.

## A source that dbt can't see

```sql
-- depends_on: {{ source('raw', 'returns') }}
{% if execute %}
  {% set returns_table = source('raw', 'returns') %}
{% endif %}

select count(*) as returns
from {{ returns_table }}

$ dbt ls --select source:raw.returns+1 --resource-type model
```

You will meet if execute again in the lesson about Jinja. The comment works for ref too.
