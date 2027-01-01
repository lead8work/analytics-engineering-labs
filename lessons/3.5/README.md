# Lesson 3.5: Check your code with no rows

dbt can send your SQL to the database without reading any rows. You find a wrong column in seconds, before you pay for the full table.

## A new model from a colleague

```sql
select
    order_id,
    courier,
    shiped_at
from {{ ref('stg_orders') }}
```

There is a mistake in this model. The column is called shipped_at, with two Ps.

## Compile doesn't see it

```text
$ dbt compile --select fct_deliveries

Finished 'compile' successfully
```

dbt compile only writes out the final SQL. By default it doesn't ask the database whether the column exists, so it finds nothing.

## Empty finds it

```text
$ dbt run --select fct_deliveries --empty

Failed model dev.fct_deliveries (table)

Referenced column "shiped_at" not found
```

dbt run --empty sends the SQL to the database. The database knows its columns, so it stops at the wrong name. No orders were read.

## How it keeps the rows out

```text
You wrote:
from {{ ref('stg_orders') }}

dbt sent:
from (select * from dev.stg_orders
      where false limit 0)
```

dbt wraps every ref() and source() in a small query that returns the columns and no rows.

## The tests pass on nothing

```text
$ dbt build --select fct_deliveries --empty
Passed test  not_null_fct_deliveries_courier

$ dbt build --select fct_deliveries
Failed test  not_null_fct_deliveries_courier
3 failed row(s)
```

With --empty the table has no rows, so the test finds nothing wrong. On the real rows it finds three orders without a courier.

## One line fixes the data

```sql
select
    order_id,
    courier,
    shipped_at
from {{ ref('stg_orders') }}
where status <> 'pending'
```

The three orders are still pending, so they don't belong here. --empty proves that the SQL runs. It doesn't check your data.

## Trap 1: a name typed by hand

```sql
select reason, count(*) as returns
from raw.returns
group by reason

$ dbt run --select rpt_returns --empty
$ dbt show --inline "select * from {{ ref('rpt_returns') }}"
3 rows
```

--empty only works on ref() and source(). A name typed by hand is read in full, and you pay for it. Write source('raw', 'returns') instead.

## Trap 2: the view that lost its rows

```text
$ dbt run --select stg_orders --empty

select count(*) from stg_orders
0
```

dbt really builds the view, with the "no rows" rule inside it. Everybody who reads it gets nothing. Run the model again without --empty to bring the rows back.

## dbt 1.11 and dbt 2

```text
dbt 1.11
$ dbt seed --empty
Error: No such option '--empty'.

dbt 2
$ dbt seed --empty
Succeeded seed  dev.countries
```

On 1.11, the version the exam asks about, dbt seed refuses --empty. On dbt 2, it works.

## Your turn

Open [the lab](../../labs/3.5-empty/README.md).
