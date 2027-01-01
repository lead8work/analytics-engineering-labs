new(){ script -qec "bash -i -c '$1'" /dev/null | tr -d '\r' | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' | tail -${2:-4}; }   # a new terminal
cd ~/bikes; echo "shell $SHELL; git $(git --version)"; cp ~/.bashrc /tmp/before
code --install-extension dbtLabsInc.dbt 2>&1 | tail -1; mkdir -p ~/.config/Code/User; echo '{"security.workspace.trust.enabled":false}' > ~/.config/Code/User/settings.json
SHELL=/bin/bash timeout 90 xvfb-run -a code --no-sandbox --disable-gpu --wait . >/dev/null 2>&1 & for i in $(seq 1 80); do [ -x ~/.local/bin/dbt ] && break; sleep 1; done; sleep 12
echo "=== 1.1: what the plugin did"; ls -l ~/.local/bin; diff /tmp/before ~/.bashrc; echo "--- new terminal"; new 'dbt --version; which -a dbt'; new 'dbt debug' 6
echo "=== 1.4"; mkdir -p ~/.dbt && cd ~/.dbt; openssl genrsa 2048 2>/dev/null | openssl pkcs8 -topk8 -nocrypt -out dbt_key.p8 && openssl rsa -in dbt_key.p8 -pubout -out dbt_key.pub 2>&1; chmod 600 dbt_key.p8; ls -l dbt_key.p8 | cut -c1-10; grep -v KEY dbt_key.pub | tr -d '\n' | wc -c
printf 'northwind_bikes:\n  target: dev\n  outputs:\n    dev: {type: snowflake, account: myorg-myaccount, user: BIKES_DBT, role: BIKES_BUILDER, warehouse: DBT_WH, database: NORTHWIND_BIKES, schema: dbt_student, private_key_path: %s}\n' ~/.dbt/dbt_key.p8 > profiles.yml; cd ~/bikes; new 'dbt debug' 40 | grep -iE "not found|auth" | cut -c1-120
echo "=== 1.7, 1.8"; curl -LsSf https://astral.sh/uv/install.sh 2>/dev/null | sh 2>&1 | tail -1; printf 'dbt-core==1.11.17\ndbt-snowflake==1.11.6\n' > requirements.txt
new 'uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-core'; new 'uv venv -q --python 3.12 ~/dbt-1.11 && uv pip install -q --python ~/dbt-1.11 -r requirements.txt; ls ~/dbt-1.11/bin/dbt'
echo "--- the Mac line as filmed"; echo "alias dbt1=~/dbt-1.11/bin/dbt" >> ~/.zshrc; new 'dbt1 --version | head -2'
echo "--- the same line into .bashrc"; echo "alias dbt1=~/dbt-1.11/bin/dbt" >> ~/.bashrc; new 'source ~/.bashrc; dbt1 --version | head -2'; new 'dbt --version'; new 'dbt1 parse'; new 'dbt parse'
