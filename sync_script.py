import boto3
import os
from azure.storage.blob import BlobServiceClient

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    bucket = os.environ['S3_BUCKET_NAME']
    
    # Connect to Azure
    azure_conn = os.environ['AZURE_CONNECTION_STRING']
    blob_service_client = BlobServiceClient.from_connection_string(azure_conn)
    
    # 1. List files from S3
    objects = s3.list_objects_v2(Bucket=bucket)
    
    for obj in objects.get('Contents', []):
        file_key = obj['Key']
        print(f"Syncing {file_key} to Azure...")
        
        # 2. Download from S3 and Upload to Azure (Streaming)
        file_data = s3.get_object(Bucket=bucket, Key=file_key)['Body'].read()
        
        blob_client = blob_service_client.get_blob_client(container="s3-backups", blob=file_key)
        blob_client.upload_blob(file_data, overwrite=True)
    
    return {"status": "success"}