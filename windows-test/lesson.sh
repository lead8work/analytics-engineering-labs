# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
mkdir -p models/big
cat > models/big/big_sources.yml <<'X'
sources:
  - name: sample
    database: snowflake_sample_data
    schema: tpch_sf100
    tables:
      - name: orders
      - name: lineitem
X
cat > models/big/stg_big_lines.sql <<'X'
select
    l_orderkey as order_id,
    l_partkey as product_id,
    l_extendedprice * (1 - l_discount) as amount
from {{ source('sample', 'lineitem') }}
X
cat > models/big/int_big_customers.sql <<'X'
{{ config(materialized='ephemeral') }}

select
    o.o_custkey as customer_id,
    count(distinct l.order_id) as orders,
    count(distinct l.product_id) as products,
    sum(l.amount) as sales
from {{ source('sample', 'orders') }} as o
join {{ ref('stg_big_lines') }} as l
    on l.order_id = o.o_orderkey
group by 1
X
cat > models/big/rpt_big_customers.sql <<'X'
{{ config(materialized='table') }}

select
    customer_id,
    orders,
    products,
    sales
from {{ ref('int_big_customers') }}
where orders >= 10
X
t dbt parse
t dbt ls --select big
t dbt compile --select rpt_big_customers
