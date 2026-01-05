output "s3_bucket_name" {
  description = "Source S3 bucket used for backup"
  value       = var.s3_bucket_name
}

output "azure_storage_account_name" {
  description = "Azure Storage Account for backups"
  value       = azurerm_storage_account.storage.name
}

output "backup_schedule" {
  description = "Backup frequency"
  value       = "Every 4 hours via AWS EventBridge"
}