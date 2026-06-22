variable "project_name" {
  description = "Project name for bucket naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "s3_app_bucket_suffix" {
  description = "Unique suffix to ensure globally unique bucket name"
  type        = string
}
