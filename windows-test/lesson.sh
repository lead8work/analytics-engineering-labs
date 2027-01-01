# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
{ printf '{{ config(transient=false) }}

'; cat models/marts/fct_orders.sql; } > ../f.sql; cp ../f.sql models/marts/fct_orders.sql
cat > models/marts/rpt_sales_live.sql <<'X'
{{ config(
    materialized='dynamic_table',
    target_lag='5 minutes',
    snowflake_warehouse='dbt_wh'
) }}

select
    o.ordered_on,
    count(*) as orders
from {{ ref('stg_orders') }} as o
group by 1
X
t dbt parse
t dbt compile --select rpt_sales_live fct_orders
