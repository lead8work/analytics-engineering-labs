-- The build role may read the raw tables, and nothing more there.
-- Run it as the admin: a grant on future tables needs more rights than the loader has.
use role accountadmin;
grant usage on schema northwind_bikes.raw to role bikes_builder;
grant select on all tables in schema northwind_bikes.raw to role bikes_builder;
grant select on future tables in schema northwind_bikes.raw to role bikes_builder;
