#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
scripts_dir="S(dirname "$(realpath "$0")")"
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

dnf module disable nodejs -y &>>$logs_file
dnf module enable nodejs:24 -y &>>$logs_file
dnf install nodejs -y &>>$logs_file
validate $? "Installing Nodejs"

id roboshop &>>$logs_file
if [ $? -ne 0 ]; then
	useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$logs_file
	validate $? "Creating Application user"
else
	echo -e "$(timestamp) [INFO] Application user already exists ${Y}SKIPPING${N}" | tee -a $logs_file
fi

rm -rf /app

mkdir -p /app

curl -L -o /tmp/user.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/user-v4.zip &>>$logs_file
cd /app
unzip /tmp/user.zip &>>$logs_file
validate $? "Unzipping the code"

npm install &>> $logs_file
validate $? "Installing dependencies"

sed -i "/s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/cart.service"
cp "$scripts_dir/cart.service" "/etc/systemd/system/user.service"

systemctl daemon-reload &>>$logs_file
systemctl enable user &>>$logs_file
systemctl start user &>>$logs_file
validate $? "Installing dependencies"

echo "$(timestamp) Scipt completed execution at $SECONDS" | tee -a $logs_file
echo "$(timestamp) [INFO] ====Script Completed Execution ======" | tee -a $logs_file