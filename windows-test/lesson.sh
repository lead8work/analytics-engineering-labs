# The commands of one lesson in Git Bash on Windows. GitHub is played by a folder on this computer, because nothing here may sign in.
cd; git config --global user.name "Sam Rider"; git config --global user.email sam@example.com; git init -q --bare hub.git -b main; git clone -q hub.git northwind_bikes 2>/dev/null; cp -r "$GITHUB_WORKSPACE"/{models,seeds,dbt_project.yml} northwind_bikes; cd northwind_bikes; git switch -q -c main 2>/dev/null; git add . 2>/dev/null; git commit -qm first; git push -q -u origin main
mkdir -p ~/.dbt; touch ~/.dbt/profiles.yml ~/.dbt/dbt_key.p8; export PATH="$HOME/.local/bin:$PATH"
t(){ echo "\$ $*"; "$@" 2>&1 | grep -v "LF will be"; echo "  [exit ${PIPESTATUS[0]}]"; }
t which dbt; t ls ~/.dbt; F=models/marts/rpt_sales_by_product.sql; ls $F; echo "-- changed" >> $F
t git status; t git switch -c shipped_products; t git commit -am "Count shipped products only"; t git push -u origin shipped_products; t git status
