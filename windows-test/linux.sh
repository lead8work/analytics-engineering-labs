# Lessons 1.1 to 1.8 on a clean Linux user with the normal shell (bash). No Snowflake.
sudo useradd -m -s /bin/bash sam; sudo cp -r "$GITHUB_WORKSPACE" /home/sam/bikes; sudo cp windows-test/linux_user.sh /home/sam/run.sh; sudo chown -R sam:sam /home/sam; sudo -u sam -i env DBT_SEND_ANONYMOUS_USAGE_STATS=false bash /home/sam/run.sh
