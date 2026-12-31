select
    reason,
    count(*) as returns
from {{ source('raw', 'returns') }}
group by reason
