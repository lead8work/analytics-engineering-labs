# Lesson 3.5: Check your code with no rows

dbt can send your SQL to the database without reading any rows. You find a wrong column in seconds, before you pay for the full table.

## compile says yes, empty says no

```sql
-- models/marts/fct_deliveries.sql
select
    order_id,
    courier,
    shiped_at
from {{ ref('stg_orders') }}

$ dbt compile --select fct_deliveries

$ dbt run --select fct_deliveries --empty
```

By default, dbt compile only writes out the SQL. dbt run --empty sends it to the database, and the database knows its columns.

## How it keeps the rows out

```sql
-- line 4, fixed
    shipped_at

$ dbt compile --select fct_deliveries --empty
```

dbt puts a small query around every ref() and source(). It returns the columns and no rows.

## Tests pass on an empty box

```text
$ dbt build --select fct_deliveries --empty

$ dbt build --select fct_deliveries
```

With --empty the table has no rows, so the test finds nothing wrong. On the real rows it finds three orders without a courier. They're still pending, so the model should leave them out.

## Trap 1: a name typed by hand

```sql
-- models/marts/rpt_returns.sql
select
    reason,
    count(*) as returns
from raw.returns
group by reason

$ dbt run --select rpt_returns --empty

$ dbt show --inline "select * from {{ ref('rpt_returns') }}"

-- better:
from {{ source('raw', 'returns') }}
```

Write source('raw', 'returns') instead of raw.returns. Then --empty works, and dbt knows where the data comes from.

## Trap 2: the view that lost its rows

```text
$ dbt run --select stg_orders --empty

$ dbt show --inline "select count(*) as orders from {{ ref('stg_orders') }}"

$ dbt run --select stg_orders
```

dbt really builds the view, with the "no rows" rule inside it. Run the model again without --empty to bring the rows back.

## Your turn

Open [the lab](../../labs/3.5-empty/README.md).
