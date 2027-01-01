# The commands of lesson 2.1 in Git Bash on Windows, with a made-up login. Nothing here signs in.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
F=models/marts/fct_orders.sql
t dbt ls --select +fct_orders --resource-type model
sed -i "s/{{ ref('stg_orders') }}/northwind_bikes.dbt_student.stg_orders/" $F
t dbt ls --select +fct_orders --resource-type model
t dbt compile --target prod --select fct_orders
t find target/compiled -name fct_orders.sql
t grep -E "from|join" $(find target/compiled -name fct_orders.sql)
t grep -rn "northwind_bikes\." models
sed -i "s/northwind_bikes.dbt_student.stg_orders/{{ ref('stg_orders') }}/" $F
t dbt compile --target prod --select fct_orders
t grep -E "from|join" $(find target/compiled -name fct_orders.sql)
sed -i "s/'raw', 'orders'/'raw', 'order'/" models/staging/stg_orders.sql
t dbt parse
