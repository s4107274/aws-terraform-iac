# Step-by-Step Setup Guide

## 1. AWS Account & IAM Setup

1. Create an AWS account if you don't have one (free tier covers all resources here)
2. Create an IAM user with programmatic access and attach these policies:
   - `AmazonEC2FullAccess`
   - `AmazonS3FullAccess`
   - `AmazonVPCFullAccess`
3. Download the access key CSV

## 2. Configure AWS CLI

```bash
aws configure
```

Enter your Access Key ID, Secret Access Key, region (`ap-southeast-2`), and output format (`json`).

Verify it works:
```bash
aws sts get-caller-identity
```

## 3. Create an EC2 Key Pair

In the AWS Console: EC2 → Key Pairs → Create Key Pair
- Name it something memorable (e.g., `my-dev-key`)
- Download the `.pem` file and move it to `~/.ssh/`
- Set permissions: `chmod 400 ~/.ssh/my-dev-key.pem`

## 4. Install Terraform

```bash
# Ubuntu/Debian
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# Verify
terraform version
```

## 5. Bootstrap Remote State (Optional but Recommended)

```bash
chmod +x scripts/setup-backend.sh
./scripts/setup-backend.sh ap-southeast-2
```

This creates an S3 bucket for remote state. Then update `backend.tf` with the bucket name printed by the script.

## 6. Configure Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
key_pair_name        = "my-dev-key"    # from Step 3
s3_app_bucket_suffix = "abc123"        # any unique random string
```

## 7. Deploy

```bash
terraform init
terraform plan
terraform apply
```

After apply completes, the outputs will show your EC2 public IP and S3 bucket name.

## 8. Test the Deployment

```bash
# Visit the EC2 HTTP server in your browser
curl http://<ec2_public_ip>

# SSH into the instance
ssh -i ~/.ssh/my-dev-key.pem ec2-user@<ec2_public_ip>
```

## 9. Tear Down (Avoid Charges)

```bash
terraform destroy
```

Type `yes` to confirm. All provisioned resources will be deleted.
