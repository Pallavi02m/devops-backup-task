# --- AZURE SIDE ---

# 1. Create a Resource Group
resource "azurerm_resource_group" "backup_rg" {
  name     = var.azure_resource_group_name
  location = "East US"
}

# 2. Create the Storage Account (The destination)
resource "azurerm_storage_account" "backup_storage" {
  name                     = "backupdestinationstg" # Must be unique globally
  resource_group_name      = azurerm_resource_group.backup_rg.name
  location                 = azurerm_resource_group.backup_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS" # Low cost local redundancy

  # Security Best Practice: Encryption is on by default
}

# 3. Create the Container (The specific "Folder" inside Azure)
resource "azurerm_storage_container" "backup_container" {
  name                  = "s3-backups"
  storage_account_name  = azurerm_storage_account.backup_storage.name
  container_access_type = "private" # No public access (Security!)
}


# --- AWS SIDE ---

# 1. The "ID Card" (IAM Role) for the sync worker
resource "aws_iam_role" "sync_role" {
  name = "s3-to-azure-sync-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 2. The "Permission Slip" (Policy) to read S3
resource "aws_iam_role_policy" "s3_read_policy" {
  name = "S3ReadPermission"
  role = aws_iam_role.sync_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:GetObject", "s3:ListBucket"]
      Effect   = "Allow"
      Resource = "*" # In a real job, you'd put the specific Bucket ARN here
    }]
  })
}

# 1. Create the Schedule (The Clock)
resource "aws_cloudwatch_event_rule" "every_four_hours" {
  name                = "sync-s3-to-azure-every-4h"
  description         = "Triggers sync every 4 hours"
  schedule_expression = "cron(0 */4 * * ? *)" # This is the magic "4 hour" string
}

# 2. Connect the Clock to the Worker (Lambda)
resource "aws_cloudwatch_event_target" "sync_target" {
  rule      = aws_cloudwatch_event_rule.every_four_hours.name
  target_id = "SyncLambda"
  arn       = aws_lambda_function.sync_worker.arn
}

# 3. Give the Clock permission to "Wake up" the Worker
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.sync_worker.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.every_four_hours.arn
}

resource "aws_lambda_function" "sync_worker" {
  filename      = "lambda_function.zip" # We will create this placeholder next
  function_name = "s3-to-azure-blob-sync"
  role          = aws_iam_role.sync_role.arn
  handler       = "sync_script.lambda_handler"
  runtime       = "python3.9"
  timeout       = 300 # 5 minutes (DevOps best practice for data tasks)

  environment {
    variables = {
      AZURE_CONNECTION_STRING = "PLACEHOLDER_FOR_SECRET" # In real life, use Secrets Manager
      S3_BUCKET_NAME          = var.existing_s3_bucket_name
    }
  }
}