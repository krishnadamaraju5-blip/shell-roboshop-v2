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

check_root() {
	if [ $user_id -ne 0 ]; then
		echo "Please run the script with administrative privileges"
		exit 1
	fi
}

mkdir -p $logs_folder

timestamp() {
	date "+%F %T"
}

validate() {
	if [ $1 -ne 0 ]; then
		echo -e "$(timestamp) [ERROR] ${2}........${R}failed${N}" | tee -a $logs_file
		exit 1
	else
		echo -e "$(timestamp) [INFO] ${2}.........${G}success${N}" | tee -a $logs_file
	fi
}

echo "$(timestamp) [INFO] ====Script started Execution====" | tee -a $logs_file

nodejs_setup(){
	dnf module disable nodejs -y &>> $logs_file
	dnf module enable nodejs:24 -y &>> $logs_file
	dnf install nodejs -y &>> $logs_file
	validate $? "Installing nodejs" &>> $logs_file
	npm install &>> $logs_file
	validate $? "Installing Dependencies"
}


java_setup() {
	dnf module enable maven:3.9 -y &>>$logs_file
	validate $? "Enabling maven"

	dnf install maven java-25-openjdk-devel -y &>>$logs_file
	validate $? "Installing maven"

	alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java"
	validate $? "Setting java 25 as default java version"

	echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" >/etc/profile.d/java.sh
	source /etc/profile.d/java.sh
	echo $JAVA_HOME
	validate $? "Setting JAVA_HOME for maven"

	mvn clean package &>>$logs_file
	validate $? "Installing dependencies"

	mv target/shipping.jar shipping.jar &>>$logs_file
	validate $? "Moving shipping.jar file"
}


python_setup(){
    dnf install python3.14 python3.14-pip -y &>> $logs_file
    validate $? "Installing Python 3.14"

    python3.14 -m venv /app/.venv &>> $logs_file
    validate $? "Creating virtual environment"

    /app/.venv/bin/pip install -r requirements.txt &>> $logs_file
    validate $? "Installing dependencies"

}

app_setup(){

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    validate $? "Creating Application user"
else
    echo -e "$(timestamp) [INFO] Application User already exists ${Y}SKIPPING${N}" | tee -a $logs_file
fi

rm -rf /app 
validate $? "Removing Old Code"

mkdir -p /app
validate $? "Creating app directory"

curl -L -o "/tmp/$app_name.zip" "https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/$app_name-v4.zip" &>> $logs_file
validate $? "Downloading $app_name"

cd /app
unzip "/tmp/$app_name.zip" &>> $logs_file
validate $? "Unzipping $app_name"

}


systemd_setup(){

	sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/$app_name.service"
	cp "$scripts_dir/$app_name.service" "/etc/systemd/system/$app_name.service"
	systemctl daemon-reload &>> $logs_file
	systemctl enable $app_name &>> $logs_file
	systemctl start $app_name &>> $logs_file
	validate $? "Starting and enabling catalogue"
}

restart(){
	systemctl restart $app_name &>> $logs_file
	validate $? "Restarting $app_name"
}

total_time() {
	echo "$(timestamp) [INFO] Script completed at $SECONDS" | tee -a $logs_file
	echo "$(timestamp) [INFO] ====Script Completed Execution====" | tee -a $logs_file
}