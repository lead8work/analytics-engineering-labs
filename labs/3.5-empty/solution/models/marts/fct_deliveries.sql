select
    order_id,
    courier,
    shipped_at
from {{ ref('stg_orders') }}
where status <> 'pending'
