
## Objective

Build a fully automated production-ready system using:

* Node.js (NestJS) – Backend
* Next.js – Frontend
* Docker & Docker Swarm
* CI/CD (GitHub Actions / Jenkins)
* AWS Infrastructure
* Terraform (Infra automation)
* Ansible (Server automation)
* Monitoring (Prometheus + Grafana + Alertmanager)

---

# 🏗️ Architecture

```
GitHub → CI/CD Pipeline
        ↓
Terraform → AWS Infrastructure
        ↓
Ansible → Server Setup
        ↓
Docker Swarm Cluster
        ↓
Applications + Monitoring + Alerts
```

---

# Terraform – AWS Infrastructure

## Resources Created

* 2 EC2 Instances (Manager + Worker)
* RDS PostgreSQL
* Security Groups

---

## Example: main.tf

```hcl
resource "aws_instance" "master" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "swarm-master"
  }
}

resource "aws_db_instance" "postgres" {
  engine            = "postgres"
  instance_class    = var.instance_class
  allocated_storage = 20

  db_name  = var.db_name
  username = var.db_user
  password = var.db_password

  publicly_accessible = false
}
```

---

## Deploy Infra

```bash
terraform init
terraform apply
```

---

#  Ansible – Server Automation

##  Roles

* docker
* swarm-master
* swarm-worker
* deploy

---

## Docker Installation Role

```yaml
- name: Install Docker
  apt:
    name:
      - docker-ce
      - docker-ce-cli
    state: present

- name: Start Docker
  service:
    name: docker
    state: started
```

👉 Full implementation: 

---

## Swarm Master

```yaml
- name: Initialize Swarm
  shell: docker swarm init

- name: Get worker token
  shell: docker swarm join-token worker -q
```

---

## Swarm Worker

```yaml
- name: Join swarm
  shell: docker swarm join --token <TOKEN> <MASTER-IP>:2377
```

---

## Deployment Role

```yaml
- name: Deploy Docker Stack
  command: docker stack deploy -c docker-stack.yml app
```

---

# Docker Swarm Stack

## docker-stack.yml

```yaml
version: "3.8"

services:
  backend:
    image: sanjaykumar2001/backendtechnotackle:latest
    deploy:
      replicas: 2

  frontend:
    image: sanjaykumar2001/frontendtechnotackle:latest
    deploy:
      replicas: 2

  nginx:
    image: nginx:latest
    ports:
      - "80:80"

  grafana:
    image: grafana/grafana
    ports:
      - "3002:3000"

networks:
  app-network:
    driver: overlay
```

---

# Nginx Configuration

```nginx
upstream frontend {
    server tasks.frontend:3001;
}

upstream backend {
    server tasks.backend:3000;
}

server {
    listen 80;

    location / {
        proxy_pass http://frontend;
    }

    location /api/ {
        proxy_pass http://backend;
    }
}
```

---

# Monitoring Stack

## Prometheus Config

```yaml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'backend'
    dns_sd_configs:
      - names: ['tasks.backend']
        port: 3000
```

---

## Alert Rules

```yaml
- alert: HighCPUUsage
  expr: 100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100) > 80
```

---

## Alertmanager

```yaml
global:
  smtp_smarthost: 'smtp.gmail.com:587'

receivers:
  - name: 'email'
    email_configs:
      - to: 'your-email@gmail.com'
```

---

# CI/CD Pipeline

## GitHub Actions Example

```yaml
name: Deploy

on:
  push:
    branches:
      - master

jobs:
  deploy:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout
        uses: actions/checkout@v3

      - name: Build Docker Image
        run: docker build -t app .

      - name: Push to DockerHub
        run: |
          docker login -u ${{ secrets.USER }} -p ${{ secrets.PASS }}
          docker push app

      - name: Run Ansible
        run: ansible-playbook deploy.yml
```

---

# End-to-End Deployment Steps

## Provision Infra

```bash
terraform apply
```

---

## Configure Servers

```bash
ansible-playbook -i inventory deploy.yml \
-e "docker_username=XXX docker_password=XXX"
```

---

## Deploy Stack

```bash
docker stack deploy -c docker-stack.yml app
```

---

## Verify

```bash
docker service ls
```

URL
Frontend: 18.61.45.183
Backend: 18.61.45.183/api