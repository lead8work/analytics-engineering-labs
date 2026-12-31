select
    p.product_name,
    sum(i.quantity) as items,
    sum(i.quantity * i.unit_price) as sales
from {{ ref('stg_order_items') }} as i
join {{ ref('stg_products') }} as p on p.product_id = i.product_id
group by p.product_name
