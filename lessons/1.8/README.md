# Lesson 1.8: Add dbt 1.11 beside dbt 2, for the exam

Each version gets its own folder and its own name. dbt opens dbt 2, and dbt1 opens dbt 1.11, so you always know which one answered.

## Install 1.11 in its own folder

```text
# requirements.txt
dbt-core==1.11.17
dbt-snowflake==1.11.6

$ uv venv --python 3.12 ~/dbt-1.11

$ uv pip install --python ~/dbt-1.11 -r requirements.txt
```

uv is the free tool from lesson 1.7 (docs.astral.sh/uv). The same command works on a Mac and in Git Bash on Windows.

## The wrong one answers

```text
$ dbt --version

$ which dbt
```

which dbt shows the program that answers. On Windows, type it in Git Bash.

## Give it its own name

```text
$ echo "alias dbt1=~/dbt-1.11/bin/dbt" >> ~/.zshrc

$ source ~/.zshrc

$ dbt1 --version | head -2

$ dbt --version
```

The file ~/.zshrc is for the normal Mac terminal. dbt 1.11 also tells you that a newer version exists. That's fine, we want this one on purpose.

## The same on Windows

```text
$ echo "alias dbt1=~/dbt-1.11/Scripts/dbt" >> ~/.bashrc

$ source ~/.bashrc

$ dbt1 --version | head -2

$ dbt --version
```

Git Bash only. PowerShell doesn't know source, and it makes a folder that is really called ~.

## One mistake, two answers

```text
{{ config(materialised='view') }}

$ dbt1 parse

$ dbt parse
```

dbt parse only reads the project. It doesn't build anything in Snowflake. dbt 1.11 remembers files it has read before, so you may see the warning only the first time. To see it again, run dbt1 parse --no-partial-parse.

## Fixed for both

```text
{{ config(materialized='view') }}

$ dbt1 parse

$ dbt parse
```

materialized, with a z, is the word dbt knows.
