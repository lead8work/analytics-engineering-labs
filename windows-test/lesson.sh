# Lesson commands that don't sign in, in Git Bash on Windows, with a made-up login.
cd; cp -r "$GITHUB_WORKSPACE" nb; cd nb; rm -rf .git windows-test; export PATH="$HOME/.local/bin:$PATH" DBT_SEND_ANONYMOUS_USAGE_STATS=false; mkdir -p ~/.dbt; touch ~/.dbt/dbt_key.p8
part(){ printf '    %s:\n      type: snowflake\n      account: myorg-myaccount\n      user: BIKES_DBT\n      role: BIKES_BUILDER\n      warehouse: DBT_WH\n      database: NORTHWIND_BIKES\n      schema: %s\n      private_key_path: C:/Users/you/.dbt/dbt_key.p8\n' $1 $2; }
{ printf 'northwind_bikes:\n  target: dev\n  outputs:\n'; part dev dbt_student; part prod analytics; } > ~/.dbt/profiles.yml
t(){ echo "\$ $*"; "$@" 2>&1 | sed 's/\x1b\[[0-9;]*m//g'; echo "  [exit ${PIPESTATUS[0]}]"; }
sed -i 's/marts: {+materialized: table}/marts: {+materialized: table, +tags: daily}/' dbt_project.yml
t dbt ls --select stg_orders+ --resource-type model
t dbt ls --select "tag:daily,stg_products+" --resource-type model
cat > ../p.ps1 <<'P'
$env:PATH = "$HOME\.local\bin;$env:PATH"
Write-Output '$ PS quoted comma'; dbt ls --select "tag:daily,stg_products+" --resource-type model
Write-Output '$ PS bare comma'; dbt ls --select tag:daily,stg_products+ --resource-type model
Write-Output '$ PS quoted space'; dbt ls --select "tag:daily stg_products+" --resource-type model
Write-Output '$ PS comma+space quoted'; dbt ls --select "tag:daily, stg_products+" --resource-type model
Write-Output '$ PS model'; dbt ls --model fct_orders
P
echo '$ powershell 5'; powershell -NoProfile -ExecutionPolicy Bypass -File ../p.ps1 2>&1 | sed 's/\x1b\[[0-9;]*m//g'
echo '$ powershell 7'; pwsh -NoProfile -File ../p.ps1 2>&1 | sed 's/\x1b\[[0-9;]*m//g'
