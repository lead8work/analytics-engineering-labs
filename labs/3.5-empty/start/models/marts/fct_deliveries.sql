select
    order_id,
    courier,
    shiped_at
from {{ ref('stg_orders') }}
