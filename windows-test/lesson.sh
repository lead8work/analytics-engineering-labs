# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
q(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -vE '^ *$|Loading|dbt 2\.|====' | tail -${N:-8}; echo "  [exit ${PIPESTATUS[0]}]"; }
S=models/staging M=models/marts
mkdir -p tests/generic
cat > tests/generic/at_least.sql <<'EOT'
{% test at_least(model, column_name, minimum) %}

select *
from {{ model }}
where {{ column_name }} < {{ minimum }}

{% endtest %}
EOT
cat > tests/paid_in_full.sql <<'EOT'
select order_id, order_total, paid
from {{ ref('fct_orders') }}
where status <> 'pending'
  and paid <> order_total
EOT
cat > tests/orders_match_totals.sql <<'EOT'
select f.order_id, f.order_total, t.order_total as items_total
from {{ ref('fct_orders') }} as f
join {{ ref('int_order_totals') }} as t on t.order_id = f.order_id
where f.order_total <> t.order_total
EOT
cat > $S/staging.yml <<'EOT'
models:
  - name: stg_order_items
    columns:
      - name: quantity
        data_tests:
          - at_least: {arguments: {minimum: 1}}
  - name: stg_orders
    columns:
      - name: courier
        data_tests:
          - not_null:
              config:
                severity: error
                warn_if: '>0'
                error_if: '>10'
                where: "status <> 'pending'"
EOT
cat > $S/sources.yml <<'EOT'
sources:
  - name: raw
    config:
      loaded_at_field: loaded_at
      freshness:
        warn_after: {count: 12, period: hour}
        error_after: {count: 24, period: hour}
    tables:
      - name: customers
      - name: products
        config: {freshness: null}
      - name: orders
        columns:
          - name: order_id
            data_tests: [unique, not_null]
      - name: order_items
      - name: payments
      - name: returns
EOT
cp labs/3.5-empty/solution/$M/* $M/ 2>/dev/null; cp -r labs/3.5-empty/solution/models/* models/
cat > $M/rpt_orders_by_country.sql <<'EOT'
select c.country_name, count(*) as orders
from {{ ref('fct_orders') }} as o
join {{ ref('dim_customers') }} as c on c.customer_id = o.customer_id
group by c.country_name
EOT
cat > $M/fct_discounts.sql <<'EOT'
select
    order_id,
    order_total,
    case
        when order_total >= 1000 then 10
        when order_total >= 500 then 5
        else 0
    end as discount_percent
from {{ ref('int_order_totals') }}
EOT
cat > $M/discounts.yml <<'EOT'
unit_tests:
  - name: discount_limits
    model: fct_discounts
    given:
      - input: ref('int_order_totals')
        rows:
          - {order_id: 1, order_total: 499}
          - {order_id: 2, order_total: 500}
          - {order_id: 3, order_total: 1000}
    expect:
      rows:
        - {order_id: 1, discount_percent: 0}
        - {order_id: 2, discount_percent: 5}
        - {order_id: 3, discount_percent: 10}
EOT
q dbt parse
q dbt ls --resource-type test --select source:raw.orders
q dbt ls --resource-type test --select paid_in_full
q dbt ls --resource-type test --select test_name:at_least
q dbt ls --resource-type test --select fct_orders
q dbt ls --resource-type test --select fct_orders --indirect-selection cautious
q dbt ls --resource-type test --select fct_orders --indirect-selection buildable
N=12 q dbt ls --select fct_orders+ dim_customers+
q dbt ls --resource-type test --select "source:*"
q dbt ls --select fct_discounts
q dbt ls --select fct_discounts --exclude-resource-type unit_test
N=14 q dbt compile --select fct_deliveries --empty
q dbt source freshness --select source:raw.orders
q dbt freshness --select fct_orders
q dbt show --inline "select datediff(hour, max(loaded_at), current_timestamp()) as hours_old from {{ source('raw', 'orders') }}"
