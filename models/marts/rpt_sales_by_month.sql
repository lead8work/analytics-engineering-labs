select
    date_trunc('month', ordered_on) as sales_month,
    count(*) as orders,
    sum(order_total) as sales
from {{ ref('fct_orders') }}
where status <> 'pending'
group by 1
