# Troubleshooting Guide

## Error: `InvalidKeyPair.NotFound`

**Cause**: The `key_pair_name` in your `terraform.tfvars` doesn't match any key pair in AWS.

**Fix**: Go to AWS Console → EC2 → Key Pairs and verify the exact name. Key pair names are case-sensitive and region-specific.

---

## Error: `BucketAlreadyExists` or `BucketAlreadyOwnedByYou`

**Cause**: S3 bucket names are globally unique. The name you chose is already taken.

**Fix**: Change `s3_app_bucket_suffix` in `terraform.tfvars` to a different random string.

---

## Error: `Error: No valid credential sources found`

**Cause**: Terraform cannot find AWS credentials.

**Fix**:
```bash
aws configure
# or
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
```
Re-run `terraform plan`.

---

## Error: `Error acquiring the state lock`

**Cause**: A previous Terraform run crashed and left a lock in DynamoDB (if configured).

**Fix**:
```bash
terraform force-unlock <LOCK_ID>
```
The lock ID is shown in the error message.

---

## `terraform init` fails with backend error

**Cause**: The S3 state bucket doesn't exist yet.

**Fix**: Either run `scripts/setup-backend.sh` first, or comment out the backend block in `backend.tf` to use local state temporarily.

---

## EC2 instance created but HTTP returns nothing

**Cause**: The `user_data` script (`yum install httpd`) takes 1-2 minutes to complete after the instance is `running`.

**Fix**: Wait 2 minutes then try `curl http://<ec2_public_ip>` again.

---

## SSH: `Permission denied (publickey)`

**Cause**: Wrong key or wrong username.

**Fix**:
```bash
# Amazon Linux 2 uses 'ec2-user', not 'ubuntu' or 'root'
ssh -i ~/.ssh/your-key.pem ec2-user@<ec2_public_ip>

# Ensure key permissions are correct
chmod 400 ~/.ssh/your-key.pem
```
