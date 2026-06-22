# Remote state configuration.
# The bucket must already exist before running terraform init.
# Run scripts/setup-backend.sh once to create it.
#
# To use remote state, uncomment the block below and set the bucket name.
# Leave it commented out for local state (e.g. during first-time setup).

# terraform {
#   backend "s3" {
#     bucket = "<your-state-bucket-name>"   # output of setup-backend.sh
#     key    = "aws-terraform-iac/terraform.tfstate"
#     region = "ap-southeast-2"
#   }
# }
