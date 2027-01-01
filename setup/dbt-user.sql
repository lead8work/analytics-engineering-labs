-- The user that dbt logs in with (lesson 1.4). It has no password, only a key.
-- Before you run it: make the key (see README.md in this folder), and paste the public half below.
use role accountadmin;

create user if not exists bikes_dbt
  type = service
  default_role = bikes_builder
  default_warehouse = dbt_wh;

grant role bikes_builder to user bikes_dbt;

alter user bikes_dbt add key pair vs_code_key
  public_key = 'PASTE_YOUR_PUBLIC_KEY_HERE'
  role_restriction = 'BIKES_BUILDER'
  days_to_expiry = 90;
