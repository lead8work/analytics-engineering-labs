# Lab 2.15: a package from Git

This folder is a small dbt package. It holds one macro, `without_tax`, and its own `dbt_project.yml`.

1. In your project, write this in `packages.yml`:

```yaml
packages:
  - git: "https://github.com/lead8work/analytics-engineering-labs.git"
    revision: main
    subdirectory: labs/2.15-our-macros
```

2. Run `dbt deps`, and then use the macro in a model: `{{ our_macros.without_tax('sum(order_total)') }}`.
3. Take the line `subdirectory` out, and run `dbt deps` again. What happens, and why?
4. Copy this folder to your computer, next to your project, and use `local` and the path to it. Change the rate, run `dbt compile`, and look at the SQL. You don't have to run `dbt deps` again.

`main` moves with every change. In real work, use a tag or a commit, so that nobody can change your project behind your back.
