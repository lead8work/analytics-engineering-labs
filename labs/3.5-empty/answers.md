# Lab 3.5: answers

1. **No problem found.** Compile only fills in the template and writes the SQL. It doesn't ask the database whether `shiped_at` exists.
2. **The column is `shipped_at`.** With `--empty`, dbt sends the real SQL to the database, but with no rows to read. The database knows its columns, so it stops at the wrong name.
3. **You can't know yet.** The table is empty. The `not_null` test looks for bad rows, and an empty table has none.
4. **The three pending orders have no courier yet.** Add `where status <> 'pending'`. `--empty` proves that the SQL runs. It says nothing about the data.
5. **The table name was typed by hand.** `--empty` only swaps `ref()` and `source()` for a version without rows. `raw.returns` is plain text, so the database read the whole table, and you would pay for it. Use `{{ source('raw', 'returns') }}`.
6. **Zero, and everybody else sees zero too.** The view was really created, with the "no rows" rule inside it. Run `dbt run --select stg_orders` once more without the flag. So keep `--empty` away from a schema that other people use.
7. **dbt 1.11 says there is no such option. dbt 2 accepts it.** The exam asks about 1.11: there, `--empty` works with run, build, snapshot and compile. A 1.11 `dbt build --empty` still loads the seed files in full.
