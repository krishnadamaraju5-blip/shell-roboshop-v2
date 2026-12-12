#!/bin/bash

app_name="frontend"
source ./common.sh
check_root

dnf module disable nginx -y &>> $logs_file
dnf module enable nginx:1.26 -y &>> $logs_file
dnf install nginx -y &>> $logs_file
validate $? "Installing Nginx"

systemctl enable nginx &>> $logs_file
systemctl start nginx  &>> $logs_file
validate $? "Enabling and Start nginx"

rm -rf /usr/share/nginx/html/* &>> $logs_file
validate $? "Removing default nginx content"

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip &>> $logs_file
cd /usr/share/nginx/html
unzip /tmp/frontend.zip &>> $logs_file
validate $? "Downloading and Unzipping the code"


sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/roboshop.conf"
cp "$script_dir/roboshop.conf" "/etc/nginx/default.d/roboshop.conf"
validate $? "Copied roboshop config"

nginx -t &>> $logs_file
validate $? "Nginx Configuration"

systemctl restart nginx &>> $logs_file
validate $? "Restarting/starting nignx"

total_time