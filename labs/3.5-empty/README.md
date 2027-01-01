# Lab 3.5: prove the code runs, for almost nothing

A colleague adds two models and asks you to check them before they go live. The first has a typing mistake. The second hides a cost. And one problem only shows up with real rows.

**Time:** about 15 minutes. **You need:** the practice project, built once with `dbt build`.

## Start
Copy the three files from `start/models/marts` into your own `models/marts` folder.

## Your tasks
1. Run `dbt compile --select fct_deliveries`. Does dbt find a problem?
2. Run `dbt run --select fct_deliveries --empty`. Read the error, and fix the column name.
3. Run `dbt build --select fct_deliveries --empty`. Everything passes. Is the model right?
4. Run `dbt build --select fct_deliveries`, now without the flag. One test fails. Find out which orders cause it, and fix the model. The table should hold delivered orders only.
5. Run `dbt run --select rpt_returns --empty`, then `dbt show --inline "select * from {{ ref('rpt_returns') }}"`. This reads the table that dbt built. The flag should give the model no rows to read, so why does it show some? Find the reason and fix it.
6. Run `dbt run --select stg_orders --empty`, then `dbt show --inline "select count(*) as n from {{ ref('stg_orders') }}"`. Look at the number. What would somebody else see who reads this view now? Put it right.
7. Only if you installed dbt 1.11: run `dbt seed --empty` there, and then on dbt 2.

## Check yourself
- `dbt build` finishes with no errors.
- `fct_deliveries` has 37 rows, and `rpt_returns` has 3.
- You can say in one sentence what `--empty` proves, and what it doesn't.

Stuck? Read `answers.md`, one task at a time. The finished files are in `solution`.
