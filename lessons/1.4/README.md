# Lesson 1.4: Connect dbt to Snowflake with a key

dbt logs in to Snowflake with a key, without a password. The private half stays on your computer, and Snowflake has the public half.

## One key, two halves

```text
$ mkdir -p ~/.dbt && cd ~/.dbt

$ openssl genrsa 2048 | openssl pkcs8 -topk8 -nocrypt -out dbt_key.p8

$ openssl rsa -in dbt_key.p8 -pubout -out dbt_key.pub

$ chmod 600 dbt_key.p8

$ grep -v KEY dbt_key.pub | tr -d '\n'; echo
```

The .dbt folder is outside the project, so the key can't end up in Git. On Windows, run these commands in Git Bash (lesson 1.1), not in PowerShell.

## A user that has no password

```sql
-- a user for dbt, without a password
create user if not exists bikes_dbt
  type = service
  default_role = bikes_builder
  default_warehouse = dbt_wh;

grant role bikes_builder to user bikes_dbt;
```

Type service means a program, not a person. It can't log in with a password.

## The key gets a name and two limits

```sql
-- the public half of the key
alter user bikes_dbt add key pair vs_code_key
  public_key = 'MIIBIjANBgkqh...'
  role_restriction = 'BIKES_BUILDER'
  days_to_expiry = 90;
```

Paste your own public half on one line. The key works with one role only, and it stops after 90 days.

## profiles.yml: how dbt connects

```text
northwind_bikes:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: myorg-myaccount
      user: BIKES_DBT
      role: BIKES_BUILDER
      warehouse: DBT_WH
      database: NORTHWIND_BIKES
      schema: dbt_student
      private_key_path: /full/path/to/.dbt/dbt_key.p8
```

Use your own account, and the full path to your own key. On Windows, write that path with C:/ at the front (C:/Users/you/.dbt/dbt_key.p8), not with /c/, or dbt can't find the key. The first line must match the profile name in dbt_project.yml.

## Test the connection first

```text
$ dbt debug
```

This tests the connection. It doesn't build anything.

## What if dbt asks for more?

```text
northwind_bikes:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: myorg-myaccount
      user: BIKES_DBT
      role: ACCOUNTADMIN
      warehouse: DBT_WH
      database: NORTHWIND_BIKES
      schema: dbt_student
      private_key_path: /full/path/to/.dbt/dbt_key.p8

$ dbt debug
```

Snowflake refuses, because the key is tied to the builder role. Put the role back after the test.

## The laptop is gone

```sql
-- this key is out, so we take it away
alter user bikes_dbt
  remove key pair vs_code_key;
```

Only for a key you don't need any more. To get back in, make a new key and add it.
