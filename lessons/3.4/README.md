# Lesson 3.4: Which tests run? The hidden rule

A test can have more than one parent. Which tests run depends on the models you pick and on the ones you leave out.

## Green, because it didn't run

```sql
-- First run setup/7-unknown-customer.sql in Snowflake
# models/marts/marts.yml
      - name: customer_id
        data_tests:
          - not_null
          - relationships:
              arguments: {to: ref('dim_customers'), field: customer_id}

$ dbt build --exclude dim_customers

$ dbt test
```

The file setup/7-unknown-customer.sql adds order 41 from customer 99. To go back, run setup/2-raw-data.sql again.

## Ask dbt ls, don't guess

```sql
-- tests/orders_match_totals.sql
select f.order_id, f.order_total, t.order_total as items_total
from {{ ref('fct_orders') }} as f
join {{ ref('int_order_totals') }} as t on t.order_id = f.order_id
where f.order_total <> t.order_total

$ dbt ls --resource-type test --select fct_orders

$ dbt ls --resource-type test --select fct_orders --indirect-selection cautious

$ dbt ls --resource-type test --select fct_orders --indirect-selection buildable
```

dbt ls only lists. It builds nothing and costs nothing in Snowflake.

## Leave out a tag, not a model

```text
# models/marts/marts.yml
      - name: customer_id
        data_tests:
          - not_null
          - relationships:
              arguments: {to: ref('dim_customers'), field: customer_id}
              config: {tags: ['nightly']}

$ dbt test --exclude tag:nightly

$ dbt test --select tag:nightly
```

A tag on a test goes under config.

## Who waits when it fails?

```sql
-- models/marts/rpt_orders_by_country.sql
select c.country_name, count(*) as orders
from {{ ref('fct_orders') }} as o
join {{ ref('dim_customers') }} as c on c.customer_id = o.customer_id
group by c.country_name

$ dbt build --select fct_orders+ dim_customers+
```

A test with two separate parents holds back only the models that read from both. From the dbt docs on dbt build, and the same in our runs on 2.0.20 and 1.11.17.
