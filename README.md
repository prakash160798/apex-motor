# 🚗 Apex Motors — End-to-End Automated AWS Deployment

End-to-end automated deployment of a Dockerized Apex Motors car dealership website on **AWS**, provisioned with **Terraform** and deployed continuously with **Jenkins**.

## Project Overview

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3, vanilla JavaScript |
| Web Server | Nginx (Alpine) |
| Containerization | Docker + Docker Compose |
| Infrastructure as Code | Terraform (AWS provider v5) |
| Cloud Platform | AWS (VPC, EC2, IGW, Route Table, Security Group, optional EIP/S3) |
| CI/CD | Jenkins Declarative Pipeline |
| Source Control | Git + GitHub (webhook-triggered) |

## Architecture Flow

```
Customer Browser
      │
      ▼
AWS Public IP (Elastic IP)
      │
      ▼
EC2 Instance (Ubuntu 22.04)
      │
      ▼
Docker Container
      │
      ▼
Nginx
      │
      ▼
Apex Motors Website
```

See `architecture-diagram.drawio` for the full CI/CD pipeline diagram (open at [diagrams.net](https://app.diagrams.net)).

## Repository Structure

```
apex-motors/
├── website/
│   ├── index.html
│   ├── about.html
│   ├── inventory.html
│   ├── categories.html
│   ├── featured-deals.html
│   ├── contact.html
│   ├── css/style.css
│   ├── js/script.js
│   └── images/
├── Dockerfile
├── docker-compose.yml
├── nginx.conf
├── infra/
│   ├── provider.tf
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── Jenkinsfile
├── architecture-diagram.drawio
├── .gitignore
└── README.md
```

## Prerequisites

- AWS account + IAM user with EC2/VPC permissions, configured locally (`aws configure`)
- An existing EC2 key pair in your target region (for SSH)
- Docker Hub account
- Terraform >= 1.5
- Jenkins server with: Docker, Terraform, SSH Agent plugin, Pipeline plugin
- Jenkins credentials configured:
  - `dockerhub-credentials` — Docker Hub username/password
  - `ec2-ssh-key` — SSH private key matching your EC2 key pair
  - `ec2-public-ip` — secret text credential holding the EC2 public IP (or wire this from `terraform output` in a scripted stage)

## 1. Local Development

```bash
cd apex-motors
docker-compose up --build
# Visit http://localhost
```

## 2. Docker Commands

```bash
# Build image
docker build -t yourdockerhubuser/apex-motors:latest .

# Run locally
docker run -d --name apex-motors -p 80:80 yourdockerhubuser/apex-motors:latest

# Push to Docker Hub
docker login
docker push yourdockerhubuser/apex-motors:latest

# View running containers
docker ps
```

## 3. Terraform Commands

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # then edit with your values

terraform init
terraform validate
terraform plan
terraform apply -auto-approve

# When done tearing things down
terraform destroy -auto-approve
```

Terraform provisions:

- A VPC (`10.0.0.0/16`) with DNS support
- A public subnet with auto-assigned public IPs
- An Internet Gateway + public route table
- A Security Group allowing HTTP (80), HTTPS (443), and SSH (22)
- An Ubuntu 22.04 EC2 instance that installs Docker via `user_data` and starts the container automatically on first boot
- An optional Elastic IP (`allocate_eip = true`) so the public address stays stable across instance replacements
- An optional S3 bucket for asset backups (`create_assets_bucket = true`)

## 4. Jenkins CI/CD Pipeline

The `Jenkinsfile` implements the following stages:

1. Checkout Source Code
2. Build Docker Image
3. Login to Docker Hub
4. Push Docker Image
5. Terraform Init
6. Terraform Validate
7. Terraform Plan
8. Terraform Apply
9. Connect to EC2 via SSH
10. Pull Latest Docker Image
11. Stop Existing Container
12. Remove Existing Container
13. Run New Container
14. Health Check
15. Deployment Success Notification

Set up a GitHub webhook pointing at `http://<jenkins-host>/github-webhook/` so every push to `main` triggers the pipeline automatically.

## 5. Verification Commands

After a deployment, verify the site is live:

```bash
# From the Jenkins host or your machine
docker ps

curl http://<EC2_PUBLIC_IP>
curl http://<EC2_PUBLIC_IP>/healthz

# From the infra/ directory
terraform output
```

## Deliverables Checklist

- [x] Complete responsive car dealership website (6 pages)
- [x] Dockerfile + docker-compose.yml + nginx.conf
- [x] Terraform configuration (VPC, subnet, IGW, route table, SG, EC2, optional EIP/S3)
- [x] Jenkins Declarative Pipeline (Jenkinsfile)
- [x] Architecture diagram (Draw.io XML)
- [x] README with deployment, verification, and rollback instructions

## Notes on Production Hardening

- Restrict `ssh_allowed_cidr` to your own IP rather than `0.0.0.0/0`.
- Move Terraform state to an S3 backend with DynamoDB locking (commented block in `provider.tf`).
- Put the EC2 instance behind an Application Load Balancer + ACM certificate for HTTPS instead of terminating TLS on the instance directly.
- Consider an Auto Scaling Group instead of a single EC2 instance for high availability.
