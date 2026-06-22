# Dev environment variable overrides
# These are safe to commit as they contain no secrets

environment        = "dev"
instance_type      = "t2.micro"
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"

# These must be set per-user — override locally or via CI secrets:
# key_pair_name      = "your-keypair"
# s3_app_bucket_suffix = "abc123"
