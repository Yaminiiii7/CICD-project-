#!/usr/bin/env bash
set -e

apt-get update -y
apt-get install -y openjdk-17-jre-headless ca-certificates wget gnupg

sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian/jenkins.io-2026.key

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

 sudo apt-get update
  sudo apt-get install fontconfig openjdk-21-jre
  sudo apt-get install jenkins

apt-get update -y
apt-get install -y jenkins

systemctl enable jenkins
systemctl start jenkins