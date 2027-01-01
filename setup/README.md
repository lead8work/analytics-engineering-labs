# Set up the bike shop in your own Snowflake

Everything you need is in this folder. You run it once. Lesson 0.2 shows it on screen.

## 1. Open a free Snowflake account

Go to https://signup.snowflake.com/. You need an email address, and no credit card. The free trial ends after 30 days, or earlier if you use up its free balance.

## 2. Build the shop and load the data

Open each file here on GitHub, copy it, paste it into an empty SQL file in Snowflake, and choose **Run all** (not only Run). Keep this order.

| File | What it does | Lesson |
|---|---|---|
| [1-snowflake-roles.sql](1-snowflake-roles.sql) | A small warehouse with a cost limit, one database, three roles | 0.2, explained in 1.3 |
| [2-raw-data.sql](2-raw-data.sql) | The shop's six raw tables, with 40 orders | 0.2 |
| [3-snowflake-grants.sql](3-snowflake-grants.sql) | dbt's role may read the raw tables, and can't change them | 0.2, explained in 1.3 |
| [6-check.sql](6-check.sql) | Counts every table and says OK, or what to do | 0.2 |

`6-check.sql` says that the schema RAW does not exist? Then file 2 or file 3 hasn't run yet.

## 3. Connect dbt (lesson 1.4)

Make a key. On a Mac use the Terminal, on Windows use Git Bash:

```bash
mkdir -p ~/.dbt && cd ~/.dbt
openssl genrsa 2048 | openssl pkcs8 -topk8 -nocrypt -out dbt_key.p8
openssl rsa -in dbt_key.p8 -pubout -out dbt_key.pub
chmod 600 dbt_key.p8
grep -v KEY dbt_key.pub | tr -d '\n'; echo
```

The last command prints the public half of the key. Paste it into [5-dbt-user.sql](5-dbt-user.sql), and run that file in Snowflake. Never share `dbt_key.p8`, and never put it into Git.

Then copy [profiles-example.yml](profiles-example.yml) into the file `profiles.yml` in the same `.dbt` folder, and change the account and the path to your key.

## 4. Get the dbt project and build it

```bash
git clone https://github.com/lead8work/analytics-engineering-labs.git
cd analytics-engineering-labs
dbt debug
dbt build
```

`dbt debug` tests the connection. `dbt build` makes 10 models and 1 seed, and runs 6 tests: 17 in total, and all of them should pass.

## Later

| File | When |
|---|---|
| [4-partner-tables.sql](4-partner-tables.sql) | Before lesson 2.2: two tables with odd names |
| [9-start-over.sql](9-start-over.sql) | Only if you want to begin again. It deletes the whole shop from Snowflake |
