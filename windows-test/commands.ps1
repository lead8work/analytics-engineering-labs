"PowerShell $($PSVersionTable.PSVersion)  home $HOME"
function T($c){ "::group::$c"; try{ $global:LASTEXITCODE=0; Invoke-Expression $c 2>&1 | Out-String -Width 200; $r=if($?){$LASTEXITCODE}else{'failed'} }catch{ "$_"; $r='failed' }; '::endgroup::'; "[$r] $c" }
New-Item -ItemType Directory -Force $HOME\.dbt | Out-Null
"northwind_bikes:`n  target: dev`n  outputs:`n    dev: {type: snowflake, account: myorg-myaccount, user: BIKES_DBT, role: BIKES_BUILDER, warehouse: DBT_WH, database: NORTHWIND_BIKES, schema: dbt_student, private_key_path: none.p8}" | Set-Content -Encoding ascii $HOME\.dbt\profiles.yml
"dbt-core==1.11.17`ndbt-snowflake==1.11.6" | Set-Content -Encoding ascii requirements.txt
T 'dbt --version'; T 'where dbt'; T 'where.exe dbt'; T 'which dbt'; T 'Get-Command dbt -All | Select-Object Source'; T 'openssl version'
T 'uv pip compile requirements.txt --python-version 3.12 --no-annotate | grep dbt-'
T 'uv venv --python 3.12 ~/dbt-1.11'; "made in home: $(Test-Path $HOME\dbt-1.11)  made in a folder called ~: $(Test-Path '.\~')"
T 'uv pip install --python ~/dbt-1.11 -r requirements.txt'; T 'source ~/.zshrc'; T '~/dbt-1.11/Scripts/dbt --version'; T 'dbt parse'
