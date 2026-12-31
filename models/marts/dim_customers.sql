select
    c.customer_id,
    c.customer_name,
    n.country_name
from {{ ref('stg_customers') }} as c
left join {{ ref('countries') }} as n on n.country_code = c.country_code
