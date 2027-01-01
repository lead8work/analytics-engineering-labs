t(){ echo "::group::$1"; eval "$1"; local r=$?; echo "::endgroup::"; echo "[$r] $1"; }
shopt -s expand_aliases; P=$PWD; echo "home $HOME"; echo "startup files:"; ls -a ~ | grep -E '^\.(bash|profile|zsh)'
t 'dbt --version'; t 'which -a dbt'; t 'which dbt'; t 'where dbt'; t 'dbt debug'
t 'mkdir -p ~/.dbt && cd ~/.dbt'; t 'openssl genrsa 2048 | openssl pkcs8 -topk8 -nocrypt -out dbt_key.p8'; t 'openssl rsa -in dbt_key.p8 -pubout -out dbt_key.pub'; t 'chmod 600 dbt_key.p8'; t "grep -v KEY dbt_key.pub | tr -d '\n' | wc -c"; ls -la ~/.dbt; rm -f dbt_key.p8 dbt_key.pub; cd "$P"
printf 'northwind_bikes:\n  target: dev\n  outputs:\n    dev: {type: snowflake, account: myorg-myaccount, user: BIKES_DBT, role: BIKES_BUILDER, warehouse: DBT_WH, database: NORTHWIND_BIKES, schema: dbt_student, private_key_path: none.p8}\n' > ~/.dbt/profiles.yml
mkdir -p ~/g && cp -r models seeds dbt_project.yml ~/g && cd ~/g
t 'git config --global user.name "Sam Rider"'; t 'git config --global user.email "sam@example.com"'; t 'git init -b main'; t 'git add .'; t 'git commit -qm "First version of the bike shop project"'; t 'git log --oneline'; t 'git switch -c shipped_only'; t 'git switch main'
printf 'dbt-core\ndbt-snowflake\n' > requirements.txt
t 'uv pip compile requirements.txt --python-version 3.12 --no-annotate --exclude-newer 2026-03-01 | grep dbt-'; t 'uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-'
printf 'dbt-core==1.11.17\ndbt-snowflake==1.11.6\n' > requirements.txt; t 'uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-'
t 'uv venv --python 3.12 ~/dbt-1.11'; ls ~/dbt-1.11
t 'uv pip install --python ~/dbt-1.11/bin/python -r requirements.txt 2>&1 | tail -2'; t 'uv pip install --python ~/dbt-1.11/Scripts/python.exe -r requirements.txt 2>&1 | tail -2'; t 'uv pip install --python ~/dbt-1.11 -r requirements.txt 2>&1 | tail -2'
t 'dbt --version'; t 'echo "alias dbt1=~/dbt-1.11/Scripts/dbt" >> ~/.bashrc'; t 'source ~/.bashrc'; t 'dbt1 --version | head -2'; t 'dbt --version'
t 'dbt1 parse'; t 'dbt parse'
echo "--- a new terminal"; "/c/Program Files/Git/bin/bash.exe" --login -i -c 'type dbt1; dbt1 --version | head -2; ls -a ~ | grep bash'
