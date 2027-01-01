# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
cp models/marts/dim_customers.sql ../dim.bak; cp models/marts/fct_orders.sql ../fct.bak
cat > models/marts/dim_customers.sql <<'X'
select
    c.customer_id,
    c.customer_name,
    n.country_name,
    count(o.order_id) as orders
from {{ ref('stg_customers') }} as c
left join {{ ref('countries') }} as n on n.country_code = c.country_code
left join {{ ref('fct_orders') }} as o on o.customer_id = c.customer_id
group by all
X
cat > models/marts/fct_orders.sql <<'X'
select
    o.order_id,
    o.customer_id,
    o.ordered_on,
    o.status,
    t.items,
    t.order_total,
    coalesce(p.amount, 0) as paid,
    c.country_name
from {{ ref('stg_orders') }} as o
join {{ ref('int_order_totals') }} as t on t.order_id = o.order_id
left join {{ ref('stg_payments') }} as p on p.order_id = o.order_id
join {{ ref('dim_customers') }} as c on c.customer_id = o.customer_id
X
t dbt build
cp ../dim.bak models/marts/dim_customers.sql; cp ../fct.bak models/marts/fct_orders.sql
cat > models/marts/rpt_customer_orders.sql <<'X'
select
    c.customer_name,
    c.country_name,
    count(o.order_id) as orders
from {{ ref('dim_customers') }} as c
left join {{ ref('fct_orders') }} as o
    on o.customer_id = c.customer_id
group by all
X
t dbt ls --select +rpt_customer_orders --resource-type model
cat > models/marts/fct_new_orders.sql <<'X'
select *
from {{ ref('stg_orders') }}
where ordered_on > (
    select max(ordered_on) from {{ ref('fct_new_orders') }}
)
X
t dbt parse
cat > models/marts/fct_new_orders.sql <<'X'
select *
from {{ ref('stg_orders') }}
where ordered_on > (
    select max(ordered_on) from {{ this }}
)
X
t dbt parse
