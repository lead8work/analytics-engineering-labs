select
    order_id,
    customer_id,
    ordered_on,
    status,
    courier,
    shipped_at
from {{ source('raw', 'orders') }}
