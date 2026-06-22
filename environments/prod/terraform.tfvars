# Prod environment variable overrides

environment        = "prod"
instance_type      = "t3.small"
vpc_cidr           = "10.1.0.0/16"
public_subnet_cidr = "10.1.1.0/24"
ssh_allowed_cidr   = "10.0.0.0/8"   # Tighter SSH restriction for prod

# These must be set per-user — override locally or via CI secrets:
# key_pair_name      = "your-keypair"
# s3_app_bucket_suffix = "xyz789"
