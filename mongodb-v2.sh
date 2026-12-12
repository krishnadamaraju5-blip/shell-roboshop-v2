#!/bin/bash
source ./common.sh

check_root

cp "$scripts_dir/mongo.repo" "/etc/yum.repos.d/mongo.repo" 
validate $? "Copying the Mongo.repo"

dnf install mongodb-org -y &>> $logs_file
validate $? "Installing mongodb"

systemctl enable mongod &>> $logs_file
systemctl start mongod &>> $logs_file
validate $? "Starting mongod"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf

systemctl restart mongod &>> $logs_file
validate $? "Restarting Mongod"

total_time
