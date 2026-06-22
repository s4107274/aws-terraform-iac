# Architecture & Design Decisions

## Why Modular Terraform?

This project uses child modules (`modules/vpc`, `modules/ec2`, `modules/s3`) rather than a flat single-file configuration. The key reasons:

- **Reusability**: Each module can be independently called with different variables to provision separate environments (dev, prod)
- **Separation of concerns**: Networking (VPC), compute (EC2), and storage (S3) are isolated — changes to one don't risk breaking others
- **Readability**: Root `main.tf` is a clean wiring layer; implementation details are encapsulated

## Why ap-southeast-2 (Sydney)?

Closest AWS region to Melbourne with full service availability. Reduces latency for local development and testing.

## Why Amazon Linux 2?

AMI is resolved dynamically via a `data` source rather than a hardcoded AMI ID. This ensures:
- Always uses the latest patched AMI
- Works across all regions without manual ID updates
- No AMI ID drift over time

## Remote State (S3 Backend)

Terraform state is stored in S3 rather than locally because:
- Local state cannot be shared across team members
- S3 versioning provides a full history and rollback capability
- State is encrypted at rest with AES-256

In a production setup, a DynamoDB table would also be added for state locking to prevent concurrent `apply` operations.

## Security Group Design

The EC2 security group follows least-privilege principles:
- SSH (port 22) is allowed but the `ssh_allowed_cidr` variable lets you restrict it to your own IP in production
- HTTP (port 80) is open for web traffic
- All outbound is allowed (required for `yum update` and package installs)

## S3 Bucket Security

All public access is blocked on the application S3 bucket. Server-side encryption (AES-256) is enforced, and a lifecycle rule automatically expires old non-current object versions after 90 days to control storage costs.
