#!/bin/bash
app_name="catalogue"
source ./common.sh
check_root

app_setup
nodejs_setup
systemd_setup

cp "$scripts_dir/mongo.repo" "/etc/yum.repos.d/mongo.repo" &>> $logs_file
validate $? "Copying mongodb repository"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing mongodb client"

product_count="mongosh --host mongodb.$domain_name --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()'"
validate $? "Connecting to MongoDB"

if [ "$product_count" -eq 0 ]; then
    mongosh --host "mongodb.$domain_name" </app/db/master-data.js &>> $logs_file
    validate $? "Products loading"
else 
    echo -e "$(timestamp) [INFO] Products already uploaded ${Y}SKIPPING${N}" &>> $logs_file
fi

restart
total_time
