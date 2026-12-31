-- The build role may read the raw tables, and nothing more there.
use role bikes_loader;
grant usage on schema northwind_bikes.raw to role bikes_builder;
grant select on all tables in schema northwind_bikes.raw to role bikes_builder;
grant select on future tables in schema northwind_bikes.raw to role bikes_builder;
