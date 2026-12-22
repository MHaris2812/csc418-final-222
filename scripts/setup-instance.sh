#!/bin/bash
# One-time setup of the EC2 instance (Amazon Linux 2023).
# Run with:  bash scripts/setup-instance.sh
set -euo pipefail

echo "=== 1/5 Swap: 2 GB of disk used as extra memory ==="
if [ ! -f /swapfile ]; then
    sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

echo "=== 2/5 Tools: Docker, Java, Maven, Ansible ==="
# Java 17 builds the app. Java 21 only runs Jenkins (current Jenkins needs it).
sudo dnf install -y git tar docker maven ansible-core fontconfig \
    java-17-amazon-corretto-devel java-21-amazon-corretto-devel
sudo systemctl enable --now docker

echo "=== 3/5 Jenkins ==="
sudo curl -fsSL -o /etc/yum.repos.d/jenkins.repo \
    https://pkg.jenkins.io/rpm-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
sudo dnf install -y jenkins

echo "=== 4/5 Jenkins settings ==="
# /tmp on Amazon Linux 2023 lives in memory and is under 1 GB on a t3.small.
# Jenkins stops running builds when temp space is that low, so give it a disk folder.
sudo install -d -o jenkins -g jenkins /var/lib/jenkins/tmp
JAVA21=$(ls -d /usr/lib/jvm/java-21-amazon-corretto*/bin/java | head -1)
sudo mkdir -p /etc/systemd/system/jenkins.service.d
sudo tee /etc/systemd/system/jenkins.service.d/override.conf > /dev/null <<EOF
[Service]
Environment="JENKINS_JAVA_CMD=$JAVA21"
Environment="JAVA_OPTS=-Djava.awt.headless=true -Xmx512m -Djava.io.tmpdir=/var/lib/jenkins/tmp"
TimeoutStartSec=600
EOF
# Let Jenkins and ec2-user run docker commands
sudo usermod -aG docker jenkins
sudo usermod -aG docker ec2-user

echo "=== 5/5 Start Jenkins (can take 2 minutes) ==="
sudo systemctl daemon-reload
sudo systemctl enable jenkins
sudo systemctl restart jenkins

echo
echo "=== DONE. Installed versions ==="
mvn -version | head -3
docker --version
ansible --version | head -1
free -h
echo
echo "Jenkins first-time password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword || echo '(already used: Jenkins is set up)'
