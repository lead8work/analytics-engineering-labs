select
    reason,
    count(*) as returns
from raw.returns
group by reason
