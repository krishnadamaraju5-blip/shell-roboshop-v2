#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
scripts_dir="$(dirname "$(realpath "$0")")"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"


if [ $user_id -ne 0 ]; then
    echo -e "$(timestamp) [INFO] ${2}......${R}failed${N}" | tee -a $logs_file
	exit 1
fi

timestamp(){
	    date "+%F %T"
}

validate(){
	if [ $1 -ne 0 ]; then
	echo -e "$(timestamp) [ERROR] ${2}.....failed${N}" | tee -a $logs_file
	exit 1
	else
	echo -e "$(timestamp) [INFO] ${2}.....success${N}" | tee -a $logs_file
    fi
}

cp "$scripts_dir/rabbitmq.repo" "/etc/yum.repos.d/rabbitmq.repo" &>> $logs_file
validate $? "Copying Rabbitmq repo"

dnf install erlang rabbitmq-server -y &>> $logs_file
validate $? "Installing Rabbitmq server"

systemctl enable rabbitmq-server &>> $logs_file
systemctl start rabbitmq-server &>> $logs_file
validate $? "Starting Rabbitmq server"

echo "$(timestamp) [INFO] Script completed at $SECONDS" | tee -a $logs_file
echo "$(timestamp) [INFO] ====Script Completed Execution====" | tee -a $logs_file


