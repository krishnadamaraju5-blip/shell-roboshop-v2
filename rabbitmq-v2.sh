#!/bin/bash

source ./common.sh

check_root

cp "$scripts_dir/rabbitmq.repo" "/etc/yum.repos.d/rabbitmq.repo" &>> $logs_file
validate $? "Copying Rabbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "Installing Rabbitmq server"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file
validate $? "Starting Rabbitmq server"

rabbitmqctl add_user roboshop roboshop123 | grep -qw "roboshop"
if [ $? -ne 0 ]; then
    rabbitmqctl add_user roboshop roboshop123 &>> $logs_file
    validate $? "Creating RabbitMQ user for Roboshop"    
else
    echo -e "$(timestamp) [INFO] RabbitMQ user already exist...${Y}SKIPPING${N}" 
fi

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*" &>> $logs_file
validate $? "Setting permissions for RabbitMQ user for Roboshop"

total_time

