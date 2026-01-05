variable "aws_region" {
  default = "us-east-1"
}

variable "existing_s3_bucket_name" {
  description = "The name of the source S3 bucket"
  type        = string
}

variable "azure_resource_group_name" {
  default = "backup-rg"
}