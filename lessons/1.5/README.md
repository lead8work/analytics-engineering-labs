# Lesson 1.5: Git: save your work so you can go back

Git keeps every version you commit. A branch and a pull request let a team change a number without breaking it for everybody.

## Start the history

```text
$ git config --global user.name "Sam Rider"

$ git config --global user.email "sam@example.com"

$ git init -b main

$ git status
```

Use your own name and email. The file .gitignore names what stays out of Git: logs, built files, logins and keys.

## The first commit

```text
$ git add .

$ git commit -m "First version of the bike shop project"

$ git log --oneline
```

The dot means everything in this folder. The message tells a colleague what this point is.

## Saved isn't committed

```text
$ git diff

$ git restore models/marts/rpt_sales_by_month.sql
```

git diff shows what changed since the last commit. git restore puts the last commit back and throws away what you did after it.

## An empty project on GitHub

```text
# On github.com: New repository, Private, without a README.
# Then GitHub shows you these commands:

git remote add origin https://github.com/YOUR-NAME/northwind-bikes.git
git branch -M main
git push -u origin main
```

Make the project private and empty. A README made on GitHub would get in the way of your first push.

## Push it to GitHub

```text
$ git remote add origin https://github.com/YOUR-NAME/northwind-bikes.git

$ git push -u origin main
```

Use your own address. The first time, VS Code asks you to sign in to GitHub in your browser.

## A branch for one change

```text
$ git switch -c shipped_only

where status = 'shipped'

$ git commit -am "Count shipped orders only"

$ git push -u origin shipped_only
```

The where line goes into models/marts/rpt_sales_by_month.sql. The letter a takes changed files that Git already knows. A new file needs git add first.

## Open a pull request

```text
Title:        Count shipped orders only

Description:  Returned orders were counted as sales.
              Finance agreed: only shipped orders count.
```

The title comes from your commit. Use the description to say why, and who agreed.

## Read it like an expert

```text
- where status <> 'pending'
+ where status = 'shipped'
```

First check that only the expected files changed. Then check that the new line does what the description says.

## Merge, and clean up

```text
Merge pull request  >  Confirm merge  >  Delete branch
```

The change is in main now. Make a new branch for the next change.

## Bring main home

```text
$ git switch main

$ git pull

$ git log --oneline

Merge pull request from shipped_only
Count shipped orders only
First version of the bike shop project
```

The merge happened on GitHub. git pull brings it to your computer.
