# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
t dbt ls --select config.materialized:view
sed 's/+materialized: table}/+materialized: table, +schema: marketing}/' dbt_project.yml > ../p2.yml; cp ../p2.yml dbt_project.yml
mkdir -p macros models/marts/finance
printf '{%% macro generate_schema_name(custom_schema_name, node) %%}\n    {{ generate_schema_name_for_env(custom_schema_name, node) }}\n{%% endmacro %%}\n' > macros/generate_schema_name.sql
t dbt ls --select rpt_sales_by_month --output json --output-keys schema
cp models/marts/rpt_sales_by_month.sql models/marts/finance/
t dbt parse
