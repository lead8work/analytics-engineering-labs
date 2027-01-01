# Lesson 1.7: dbt 1.11, dbt 2, Fusion: which is which

dbt has two generations, v1 and v2. Fusion was the first name of v2. Write the version into your install file, or the day decides which dbt you get.

## dbt runs on your computer

```text
$ dbt --version

$ which dbt
```

dbt 2 is free and runs on your own computer, without an account. The dbt platform (many still say dbt Cloud) is dbt's website that runs it for you.

## Which version should you use?

```text
https://docs.getdbt.com/docs/dbt-versions

v2.0    Active support
```

Look at the list yourself, the dates move: docs.getdbt.com/docs/dbt-versions. The exam guide still says dbt Core 1.11.

## An install file with no version

```text
# requirements.txt
dbt-core
dbt-snowflake
```

dbt-core is dbt itself. dbt-snowflake is the part that talks to Snowflake.

## Same file, another day, another dbt

```text
$ uv pip compile requirements.txt --python-version 3.12 --no-annotate --exclude-newer 2026-03-01 | grep dbt-

$ uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-
```

To try it, install uv first (docs.astral.sh/uv). The command only answers, it installs nothing. Your numbers for today will be newer than ours. If uv warns about secure-local-storage, go on: the versions it lists are still right.

## From February 2, 2027

```text
https://docs.getdbt.com/docs/dbt/dbt-namespace-migration

Starting February 2, 2027, pip and uv will install dbt v2 by default
when you install these packages without pinning a version.
```

An exact version, or a limit below 2, keeps you on version 1. Only dbt-snowflake, dbt-bigquery, dbt-redshift and dbt-core change.

## Write the version down

```text
# requirements.txt
dbt-core==1.11.17
dbt-snowflake==1.11.6

$ uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-
```

Change the number in a pull request, so the whole team sees it.
