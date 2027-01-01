# Lesson 1.1: Set up VS Code for dbt

VS Code, one plugin and dbt itself. Do it once, and use the three checks when the editor and dbt don't find each other.

## One editor, one plugin

```text
code.visualstudio.com

On the left: Extensions
Search: dbt, by dbt Labs

Install
```

Get VS Code from code.visualstudio.com. In Extensions, take the plugin from dbt Labs. It is free and also downloads dbt 2.

## Open the folder, not a file

```text
File: Open Folder

northwind_bikes/
  models/
  seeds/
  dbt_project.yml
```

Open the whole folder that has dbt_project.yml in it, not a single file and not the folder above.

## The quiet switch

```text
Restricted Mode is intended for safe code browsing.
Trust this folder to enable all features.
```

In Restricted Mode the plugin stays off, with no error. VS Code starts there with every new folder.

## The sign that it works

```text
Manage

Trust

bottom bar: dbt
```

Click Manage, then Trust, for a project you know. When the bottom bar shows dbt, the plugin is awake.

## On Windows: get Git Bash

```text
https://git-scm.com/install/windows

Click here to download
```

Only for Windows: git-scm.com/install/windows. Git Bash comes with Git. Close VS Code and open it again after the install.

## On Windows: use it in VS Code

```text
Control + Shift + P

Terminal: Select Default Profile

Git Bash
```

Ctrl+Shift+P, then Terminal: Select Default Profile, then Git Bash. An open terminal doesn't change, so open a new one.

## On Windows: tell Git Bash where dbt is

```text
$ dbt --version

$ echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

$ source ~/.bashrc

$ dbt --version
```

Only for Windows, and only once. The plugin tells PowerShell where dbt is, but not Git Bash. Next time, Git Bash may say that it makes a file called .bash_profile for you. That is fine.

## Ask the terminal too

```text

```

Use a new terminal. On Windows, use Git Bash, and both commands are the same. Two lines mean two programs called dbt.

## At work: an older project

```text
.vscode/settings.json

{
  "dbt.dbtMajorVersion": "v1"
}
```

For a project that still runs on dbt 1.11. This setting belongs to that one project, so your others stay on dbt 2.

## An error that is good news

```text
$ dbt debug

[error] no profiles.yml found
```

dbt runs and found the project. Only the login is missing. That is right at this point of the course.
