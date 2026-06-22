#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────
# setup-backend.sh
# Bootstraps the S3 bucket used for Terraform remote state storage.
# Run this ONCE before your first `terraform init`.
# ─────────────────────────────────────────────────────────────────
set -euo pipefail

REGION="${1:-ap-southeast-2}"
BUCKET_NAME="terraform-state-$(aws sts get-caller-identity --query Account --output text)-${REGION}"

echo "[INFO] Creating Terraform state bucket: ${BUCKET_NAME} in ${REGION}"

# Create bucket (us-east-1 does not use LocationConstraint)
if [ "$REGION" = "us-east-1" ]; then
  aws s3api create-bucket \
    --bucket "${BUCKET_NAME}" \
    --region "${REGION}"
else
  aws s3api create-bucket \
    --bucket "${BUCKET_NAME}" \
    --region "${REGION}" \
    --create-bucket-configuration LocationConstraint="${REGION}"
fi

# Enable versioning so state history is preserved
aws s3api put-bucket-versioning \
  --bucket "${BUCKET_NAME}" \
  --versioning-configuration Status=Enabled

# Block all public access
aws s3api put-public-access-block \
  --bucket "${BUCKET_NAME}" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

# Enable AES-256 encryption
aws s3api put-bucket-encryption \
  --bucket "${BUCKET_NAME}" \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

echo ""
echo "[SUCCESS] State bucket ready: ${BUCKET_NAME}"
echo ""
echo "Next steps:"
echo "  1. Uncomment the backend block in backend.tf"
echo "  2. Set bucket = \"${BUCKET_NAME}\" in backend.tf"
echo "  3. Run: terraform init"
