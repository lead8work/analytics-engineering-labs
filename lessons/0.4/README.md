# Lesson 0.4: Your free Snowflake account and the shop's data

Do this once, before lesson 1.1. You open a free Snowflake account and run three files. Then you have the same bike shop that you see in the videos. Every file is in the [setup folder](../../setup/README.md).

## Open the free account

```text
# The free trial
https://signup.snowflake.com/
```

As of January 1, 2027, the trial lasts 30 days, or until the free credits are used up. Then Snowflake pauses the account until you add a card. You don't need a card to start.

## Get the setup files

```text
# All files of this course
https://github.com/lead8work/analytics-engineering-labs
```

You can also click on a file on GitHub and copy it. The ZIP is easier, because you get all the files at once.

## File 1: who may do what

```text
# Snowflake: Add new, Upload files
1-snowflake-roles.sql
2-raw-data.sql
3-snowflake-grants.sql
check.sql

# Open 1-snowflake-roles.sql, then choose Run all
```

In Snowflake's menu, the page is under Projects, then Workspaces. Run all runs the whole file. Its short cut is Cmd+Shift+Return on a Mac. The blue button alone runs only one command.

## File 2: the shop's data

```text
# Open 2-raw-data.sql, then choose Run all
use role bikes_loader;
use warehouse dbt_wh;
use database northwind_bikes;

create schema if not exists raw;

# ... six tables with their rows: the whole file is in the setup folder

select count(*) as orders from raw.orders;
```

You can run this file again at any time. Every table is made new, so no row is there twice.

## The check says no

```text
# Open check.sql, then choose Run all
use role bikes_builder;
use secondary roles none;
use warehouse dbt_wh;
```

Does not exist or not authorized: Snowflake uses one message for both. First ask which role you are, then ask if the thing is there.

## File 3, and the check again

```text
# Open 3-snowflake-grants.sql, then choose Run all
# Then open check.sql again, and choose Run all
```

If a table doesn't say OK, run file 2 again, and then the check.
