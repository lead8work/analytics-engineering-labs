select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    o.status,
    t.items,
    t.order_total,
    coalesce(p.amount, 0) as paid
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id
