# Northwind Bikes: the practice project

A small bike shop with 40 orders. Ten models, one seed file and six raw tables, so it stays far below the free plan's limit of 3,000 built models a month.

1. Run `setup/1-snowflake-roles.sql` in Snowflake, then `setup/2-raw-data.sql`, then `setup/3-snowflake-grants.sql`.
2. Connect dbt to the database `northwind_bikes` with the role `bikes_builder` (lesson 1.3).
3. Run `dbt build`. Everything should pass.

Each folder in `labs` belongs to one lesson: what to do, the files to start with, and the answers.

## Code by lesson

- [Lesson 3.5: Check your code with no rows](lessons/3.5-check-your-code-with-no-rows.md), with [a lab](labs/3.5-empty/README.md)

Unofficial. Not made or approved by dbt Labs or Snowflake.
