# devops-backup-task
# Multi-Cloud S3 to Azure Blob Storage Sync

## 1. Project Overview
This project provides an Infrastructure as Code (IaC) solution using **Terraform** to automate the backup of data from an **AWS S3 Bucket** to an **Azure Blob Storage Container** every 4 hours.

## 2. Architecture & Approach
I chose a **Serverless Architecture** using AWS Lambda and AWS EventBridge for the following reasons:
* **Cost-Efficiency:** No servers are running 24/7. We only pay for the few seconds the sync script runs.
* **Scalability:** AWS Lambda handles the compute, and Azure Storage handles the data scaling automatically.
* **Security:** Uses IAM Roles with "Least Privilege" (only `GetObject` permissions).



## 3. How it Works
1. **Trigger:** AWS EventBridge is configured with a cron expression `0 */4 * * ? *` to trigger every 4 hours.
2. **Compute:** An AWS Lambda function (Python) is invoked.
3. **Data Flow:** The script lists objects in S3, streams them into memory, and uploads them directly to the Azure Blob Container.
4. **Security:** Azure Storage is set to `private` to prevent unauthorized public access.

## 4. Security Considerations
* **No Hardcoded Secrets:** The code uses Terraform variables. In a production environment, I would use **AWS Secrets Manager** or **Azure Key Vault** to store the Azure Connection String.
* **IAM Roles:** The Lambda function uses a dedicated IAM role instead of root user keys.

## 5. How to Deploy
1. Install Terraform.
2. Run `terraform init` to download providers.
3. Run `terraform plan` to preview the infrastructure.
4. Run `terraform apply` to deploy.
