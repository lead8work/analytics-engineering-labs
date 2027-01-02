# Set up the bike shop in your own Snowflake

Everything you need is in this folder. You run it once. Lesson 0.4 shows it on screen.

## 1. Open a free Snowflake account

Go to https://signup.snowflake.com/. You need an email address, and no credit card. The free trial ends after 30 days, or earlier if you use up its free balance.

## 2. Build the shop and load the data

On the first page of this project, click on **Code**, then **Download ZIP**, and open the ZIP. In Snowflake, go to **Projects**, then **Workspaces**. Click on **Add new**, then **Upload files**, and take the files from the `setup` folder. Open each one and choose **Run all**, in the small menu next to the blue button. The blue button alone runs only one command. Keep this order.

| File | What it does | Lesson |
|---|---|---|
| [1-snowflake-roles.sql](1-snowflake-roles.sql) | A small warehouse with a cost limit, one database, three roles | 0.4, explained in 1.3 |
| [2-raw-data.sql](2-raw-data.sql) | The shop's six raw tables, with 40 orders | 0.4 |
| [3-snowflake-grants.sql](3-snowflake-grants.sql) | dbt's role may read the raw tables, and can't change them | 0.4, explained in 1.3 |
| [check.sql](check.sql) | Counts every table and says OK, or what to do | 0.4 |

`check.sql` says that the schema RAW does not exist? Then file 2 or file 3 hasn't run yet.

## 3. Connect dbt (lesson 1.4)

Make a key. On a Mac use the Terminal, on Windows use Git Bash:

```bash
mkdir -p ~/.dbt && cd ~/.dbt
openssl genrsa 2048 | openssl pkcs8 -topk8 -nocrypt -out dbt_key.p8
openssl rsa -in dbt_key.p8 -pubout -out dbt_key.pub
chmod 600 dbt_key.p8
grep -v KEY dbt_key.pub | tr -d '\n'; echo
```

The last command prints the public half of the key. Paste it into [dbt-user.sql](dbt-user.sql), and run that file in Snowflake. Never share `dbt_key.p8`, and never put it into Git.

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
| [5-split-payment.sql](5-split-payment.sql) | Before lesson 3.1: one order is paid in two parts |
| [6-typing-mistake.sql](6-typing-mistake.sql) | Before lessons 3.2 and 3.3, after file 5: the gift card is typed in wrong, 40 instead of 400 |
| [7-unknown-customer.sql](7-unknown-customer.sql) | Before lesson 3.4: an order from a customer who doesn't exist |
| [8-late-load.sql](8-late-load.sql) | Before lesson 3.7: the orders are 30 hours late. Run it on the day you take the lesson |
| [start-over.sql](start-over.sql) | Only if you want to begin again. It deletes the whole shop from Snowflake, and dbt's login too. Then run files 1, 2, 3 and dbt-user.sql again |

Files 5 to 8 each put one problem into the raw data. After lessons 3.3, 3.4 and 3.7, run [2-raw-data.sql](2-raw-data.sql) again, and the data is clean.
