# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
printf '  - name: partner\n    tables:\n      - name: repairs\n        identifier: RPR_TKT_V2_FINAL\n      - name: reviews\n        identifier: bikeReviews\n        quoting:\n          identifier: true\n      - name: warranties\n' >> models/staging/sources.yml
printf "{%% if execute %%}\n  {%% set returns_table = source('raw', 'returns') %%}\n{%% endif %%}\n\nselect count(*) as returns\nfrom {{ returns_table }}\n" > models/marts/rpt_returns.sql
t dbt parse
for n in repairs reviews warranties; do t dbt compile --inline "select * from {{ source('partner', '$n') }}"; done
t dbt ls --select source:raw.orders+ --resource-type model
t dbt ls --select source:raw.orders+1 --resource-type model
t dbt ls --select source:raw.returns+1 --resource-type model
{ echo "-- depends_on: {{ source('raw', 'returns') }}"; cat models/marts/rpt_returns.sql; } > x; mv x models/marts/rpt_returns.sql
t dbt ls --select source:raw.returns+1 --resource-type model
