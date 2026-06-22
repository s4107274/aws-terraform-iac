# AWS Infrastructure as Code with Terraform

![Terraform](https://img.shields.io/badge/Terraform-1.x-7B42BC?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws)
![License](https://img.shields.io/badge/License-MIT-green)

A production-ready Infrastructure as Code (IaC) project that provisions a complete AWS environment using Terraform. This project demonstrates core DevOps practices including modular infrastructure design, remote state management, and environment separation.

---

## Architecture Overview

```
                        ┌─────────────────────────────────────────┐
                        │              AWS Region                  │
                        │                                         │
                        │   ┌─────────────────────────────────┐   │
                        │   │            VPC                  │   │
                        │   │   CIDR: 10.0.0.0/16             │   │
                        │   │                                 │   │
                        │   │  ┌──────────────────────────┐   │   │
                        │   │  │    Public Subnet          │   │   │
                        │   │  │    10.0.1.0/24            │   │   │
                        │   │  │                          │   │   │
                        │   │  │  ┌────────────────────┐  │   │   │
                Internet│───┼──┼──┤   EC2 Instance     │  │   │   │
                        │   │  │  │   (Amazon Linux 2) │  │   │   │
                        │   │  │  │   t2.micro (free)  │  │   │   │
                        │   │  │  └────────────────────┘  │   │   │
                        │   │  │           │              │   │   │
                        │   │  └──────────┼───────────────┘   │   │
                        │   │             │                   │   │
                        │   │  ┌──────────▼────────────────┐  │   │
                        │   │  │  Internet Gateway         │  │   │
                        │   │  └───────────────────────────┘  │   │
                        │   └─────────────────────────────────┘   │
                        │                                         │
                        │   ┌─────────────────────────────────┐   │
                        │   │   S3 Bucket (App Storage)       │   │
                        │   │   + S3 Bucket (Terraform State) │   │
                        │   └─────────────────────────────────┘   │
                        └─────────────────────────────────────────┘
```

---

## Project Structure

```
aws-terraform-iac/
├── main.tf                  # Root module - wires all child modules
├── variables.tf             # Root-level input variables
├── outputs.tf               # Root-level outputs
├── terraform.tfvars.example # Example variable values (safe to commit)
├── versions.tf              # Terraform and provider version constraints
├── backend.tf               # Remote state configuration (S3 backend)
│
├── modules/
│   ├── vpc/
│   │   ├── main.tf          # VPC, subnets, IGW, route tables
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── ec2/
│   │   ├── main.tf          # EC2 instance, security group, key pair
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── s3/
│       ├── main.tf          # S3 bucket with versioning and encryption
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/
│   ├── dev/
│   │   └── terraform.tfvars # Dev-specific variable values
│   └── prod/
│       └── terraform.tfvars # Prod-specific variable values
│
├── scripts/
│   └── setup-backend.sh     # One-time script to bootstrap S3 remote state
│
├── docs/
│   ├── ARCHITECTURE.md      # Detailed architecture decisions
│   ├── SETUP.md             # Step-by-step setup guide
│   └── TROUBLESHOOTING.md   # Common errors and fixes
│
└── .github/
    └── workflows/
        └── terraform.yml    # CI pipeline: fmt, validate, plan on PR
```

---

## What Gets Provisioned

| Resource | Details |
|---|---|
| **VPC** | Custom VPC with CIDR `10.0.0.0/16` |
| **Public Subnet** | `10.0.1.0/24` in first AZ |
| **Internet Gateway** | Attached to VPC for public internet access |
| **Route Table** | Routes `0.0.0.0/0` through IGW |
| **Security Group** | Allows SSH (22) and HTTP (80) inbound |
| **EC2 Instance** | `t2.micro` Amazon Linux 2 (free tier eligible) |
| **S3 App Bucket** | Versioned, AES-256 encrypted, public access blocked |
| **S3 State Bucket** | Terraform remote state storage with versioning |

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.3.0
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) >= 2.x configured
- AWS account with IAM permissions for EC2, VPC, S3
- An EC2 key pair already created in your target AWS region

### Configure AWS CLI

```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region name: ap-southeast-2   # Sydney - closest to Melbourne
# Default output format: json
```

---

## Quick Start

### Step 1 — Bootstrap Remote State (one-time)

```bash
chmod +x scripts/setup-backend.sh
./scripts/setup-backend.sh
```

This creates the S3 bucket used to store Terraform state remotely.

### Step 2 — Copy and configure variables

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values (key pair name, bucket name, etc.)
```

### Step 3 — Initialise Terraform

```bash
terraform init
```

### Step 4 — Preview the plan

```bash
terraform plan
```

### Step 5 — Apply infrastructure

```bash
terraform apply
# Type 'yes' when prompted
```

### Step 6 — Destroy when done (avoid AWS charges)

```bash
terraform destroy
```

---

## Using Environment-Specific Configs

```bash
# Deploy dev environment
terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply -var-file="environments/dev/terraform.tfvars"

# Deploy prod environment
terraform plan -var-file="environments/prod/terraform.tfvars"
terraform apply -var-file="environments/prod/terraform.tfvars"
```

---

## Outputs After Apply

```
ec2_public_ip       = "13.x.x.x"
ec2_instance_id     = "i-0abc123..."
vpc_id              = "vpc-0abc123..."
subnet_id           = "subnet-0abc123..."
s3_app_bucket_name  = "my-app-bucket-dev-..."
```

### SSH into your EC2 instance

```bash
ssh -i ~/.ssh/<your-key>.pem ec2-user@<ec2_public_ip>
```

---

## Security Considerations

- **Never commit `terraform.tfvars`** — it may contain sensitive values. It is in `.gitignore`.
- **Never commit `terraform.tfstate`** — use remote state (S3 backend) always.
- S3 buckets are created with **public access fully blocked** and **AES-256 server-side encryption**.
- Security group restricts SSH to port 22 only — tighten `ssh_allowed_cidr` to your own IP in production.
- IAM credentials are sourced from AWS CLI profile, never hardcoded.

---

## CI/CD Pipeline

A GitHub Actions workflow runs on every Pull Request:

1. `terraform fmt -check` — enforces consistent formatting
2. `terraform validate` — checks configuration syntax
3. `terraform plan` — shows planned changes as a PR comment

See [`.github/workflows/terraform.yml`](.github/workflows/terraform.yml) for full details.

---

## License

MIT — see [LICENSE](LICENSE) for details.
