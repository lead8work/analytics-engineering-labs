# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
mkdir -p ../our_macros/macros
cat > ../our_macros/dbt_project.yml <<'EOT'
name: our_macros
version: '1.0.0'
EOT
cat > ../our_macros/macros/without_tax.sql <<'EOT'
{% macro without_tax(column, rate=0.21) %}
    round({{ column }} / (1 + {{ rate }}), 2)
{% endmacro %}
EOT
cat > packages.yml <<'EOT'
packages:
  - local: ../our_macros
EOT
t dbt deps
sed -i "s/sum(order_total) as sales/sum(order_total) as sales, {{ our_macros.without_tax('sum(order_total)') }} as sales_without_tax/" models/marts/rpt_sales_by_month.sql
t dbt compile --select rpt_sales_by_month
sed -i 's/0.21/0.25/' ../our_macros/macros/without_tax.sql
t dbt compile --select rpt_sales_by_month
mv ../our_macros ../gone
rm -rf dbt_packages package-lock.yml
t dbt deps
cat > packages.yml <<'EOT'
packages:
  - git: "https://github.com/lead8work/analytics-engineering-labs.git"
    revision: main
    subdirectory: labs/2.15-our-macros
EOT
rm -rf dbt_packages package-lock.yml
t dbt deps
t dbt compile --select rpt_sales_by_month
