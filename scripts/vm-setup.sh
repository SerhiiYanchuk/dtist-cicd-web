#!/usr/bin/env bash
# VM setup (Ubuntu 24.04 on AWS EC2) for Lab 1.
# Usage:  bash vm-setup.sh <dockerhub_username>
# Installs Docker, runs the app container on port 80
# and watchtower, which updates the container when a new image is published.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: bash vm-setup.sh <dockerhub_username>" >&2
  exit 1
fi
DOCKERHUB_USER="$1"
IMAGE="${DOCKERHUB_USER}/dtist-cicd-web:latest"
APP_NAME="dtist-cicd-web"

echo "==> 1. Installing Docker"
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sudo sh
fi
sudo usermod -aG docker "$USER" || true
sudo systemctl enable --now docker
sudo docker --version

echo "==> 2. Starting app container (${IMAGE}) on port 80"
sudo docker rm -f "${APP_NAME}" >/dev/null 2>&1 || true
sudo docker run -d \
  --name "${APP_NAME}" \
  --restart always \
  -p 80:80 \
  "${IMAGE}"

echo "==> 3. Starting watchtower (checks for new images every 30 s)"
# DOCKER_API_VERSION is required because newer Docker Engine (29+) rejects
# the old API version watchtower was built with.
sudo docker rm -f watchtower >/dev/null 2>&1 || true
sudo docker run -d \
  --name watchtower \
  --restart always \
  -e DOCKER_API_VERSION=1.44 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  containrrr/watchtower \
  --interval 30 --cleanup "${APP_NAME}"

echo "==> Done"
sudo docker ps
PUBLIC_IP="$(curl -s --max-time 3 https://checkip.amazonaws.com || echo '<public-ip>')"
echo "App URL: http://${PUBLIC_IP}/"
