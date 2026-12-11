#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
scripts_dir="$(dirname "$(realpath "$0")")"
domain_name="daws92s.cloud"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
	echo "Please run the script with administrative privileges"
	exit 1
fi

mkdir -p $logs_folder

timestamp() {
	date "+%F %T"
}

validate() {
	if [ $1 -ne 0 ]; then
		echo -e "$(timestamp) [ERROR] ${2}......${R}failed${N}" | tee -a $logs_file
		exit 1
	else
		echo -e "$(timestamp) [INFO]  ${2}......${G}success${N}" | tee -a $logs_file
	fi
}

echo "$(timestamp) [INFO] ====Script Started Execution====" | tee -a $logs_file


dnf module disable nginx -y &>> $logs_file
dnf module enable nginx:1.26 -y &>> $logs_file
dnf install nginx -y &>> $logs_file
validate $? "Installing Nginx"

systemctl enable nginx &>> $logs_file
systemctl start nginx &>> $logs_file
validate $? "Installing nginx"

rm -rf /usr/share/nginx/html/*
validate $? "Removing the default code"

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip &>> $logs_file
cd /usr/share/nginx/html 
unzip /tmp/frontend.zip &>> $logs_file
validate $? "Unzipping the code"


sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/roboshop.conf"
cp "$scripts_dir/roboshop.conf" "/etc/nginx/default.d/roboshop.conf"

nginx -t &>> $logs_file
validate $? "Nginx Configuration"
systemctl restart nginx &>> $logs_file
validate $? "Restarting Nginx"

echo "$(timestamp) [INFO] Scirpt completed at $SECONDS"
echo  "$(timestamp) [INFO] ===Script Completed Execution====" | tee -a $logs_file