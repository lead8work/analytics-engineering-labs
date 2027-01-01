# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
cat > models/staging/stg_returns.sql <<'X'
select
    return_id,
    order_id,
    lower(trim(reason)) as return_reason
from {{ source('raw', 'returns') }}
X
cat > models/intermediate/int_paid_orders.sql <<'X'
select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    t.order_total
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t
    on t.order_id = o.order_id
where o.status <> 'pending'
X
cat > models/marts/rpt_country_overview.sql <<'X'
select
    c.country_name,
    count(*) as orders,
    sum(o.order_total) as sales,
    count(r.order_id) as returned_orders
from {{ ref('int_paid_orders') }} as o
join {{ ref('dim_customers') }} as c
    on c.customer_id = o.customer_id
left join {{ ref('stg_returns') }} as r
    on r.order_id = o.order_id
group by c.country_name
X
t dbt parse
t dbt ls --select +rpt_country_overview --resource-type model
t dbt compile --select +rpt_country_overview
