select
    product_id,
    product_name,
    list_price
from {{ source('raw', 'products') }}
