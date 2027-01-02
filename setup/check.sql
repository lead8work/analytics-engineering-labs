-- Is everything there? Run it after files 1, 2 and 3 (lesson 0.3).
-- It asks as the builder, the role that dbt uses. So it checks the data and the rights together.
use role bikes_builder;
use secondary roles none;
use warehouse dbt_wh;

select table_name, rows_now, rows_expected, iff(rows_now = rows_expected, 'OK', 'run file 2 again') as result
from (
select 'customers' as table_name, count(*) as rows_now, 8 as rows_expected from northwind_bikes.raw.customers
union all
select 'products', count(*), 6 from northwind_bikes.raw.products
union all
select 'orders', count(*), 40 from northwind_bikes.raw.orders
union all
select 'order_items', count(*), 74 from northwind_bikes.raw.order_items
union all
select 'payments', count(*), 37 from northwind_bikes.raw.payments
union all
select 'returns', count(*), 4 from northwind_bikes.raw.returns
)
order by table_name;
