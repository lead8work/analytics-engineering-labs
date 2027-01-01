# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
mkdir -p macros
cat > macros/without_tax.sql <<'EOT'
{% macro without_tax(column, rate=0.21) %}
    round({{ column }} / (1 + {{ rate }}), 2)
{% endmacro %}
EOT
sed -i "s/sum(order_total) as sales/sum(order_total) as sales, {{ without_tax('sum(order_total)') }} as sales_without_tax/" models/marts/rpt_sales_by_month.sql
t dbt compile --select rpt_sales_by_month
cp models/marts/dim_customers.sql ../d.sql
echo "-- left join {{ ref('stg_regions') }} as r" >> models/marts/dim_customers.sql
t dbt parse
cp ../d.sql models/marts/dim_customers.sql
printf "vars:\n  first_day: '2026-10-01'\n" >> dbt_project.yml
sed -i "s/where status <> 'pending'/where status <> 'pending' and ordered_on >= '{{ var('first_day') }}'/" models/marts/rpt_sales_by_month.sql
t dbt compile --select rpt_sales_by_month --vars "first_day: 2026-09-01"
cat > models/marts/rpt_orders_by_month.sql <<'EOT'
select
    date_trunc('month', ordered_on) as sales_month,
    {% for s in ['shipped', 'pending', 'returned'] %}
    count_if(status = '{{ s }}') as {{ s }},
    {% endfor %}
from {{ ref('fct_orders') }}
group by 1
EOT
t dbt compile --select rpt_orders_by_month
cat > packages.yml <<'EOT'
packages:
  - package: dbt-labs/dbt_utils
    version: [">=1.1.0", "<2.0.0"]
EOT
t dbt deps
cat > models/marts/fct_order_lines.sql <<'EOT'
select
    {{ dbt_utils.generate_surrogate_key(['order_id', 'product_id']) }} as line_key,
    order_id,
    product_id,
    quantity
from {{ ref('stg_order_items') }}
EOT
t dbt compile --select fct_order_lines
t dbt deps --upgrade
cat > ../v.ps1 <<'EOT'
$env:PATH = "$HOME\.local\bin;$env:PATH"
Write-Output '$ PS vars'; dbt compile --select rpt_sales_by_month --vars "first_day: 2026-09-01"
Write-Output '$ PS inline'; dbt compile --inline "select count(*) as orders from {{ ref('fct_orders') }}"
EOT
powershell -NoProfile -ExecutionPolicy Bypass -File ../v.ps1 2>&1 | sed 's/\x1b\[[0-9;]*m//g'
