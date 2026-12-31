select
    payment_id,
    order_id,
    amount,
    payment_method
from {{ source('raw', 'payments') }}
