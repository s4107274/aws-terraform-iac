output "app_bucket_name" {
  description = "Name of the application S3 bucket"
  value       = aws_s3_bucket.app.id
}

output "app_bucket_arn" {
  description = "ARN of the application S3 bucket"
  value       = aws_s3_bucket.app.arn
}

output "app_bucket_domain" {
  description = "Domain name of the S3 bucket"
  value       = aws_s3_bucket.app.bucket_regional_domain_name
}
