import json
import boto3
import uuid
import os
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table_name = os.environ.get('TABLE_NAME', 'JobApplications')
table = dynamodb.Table(table_name)

def lambda_handler(event, context):
  
    cors_headers = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type',
        'Access-Control-Allow-Methods': 'OPTIONS,POST,GET'
    }
    
    try:
        http_method = event.get('requestContext', {}).get('http', {}).get('method')
        
        if http_method == 'GET':
            response = table.scan()
            items = response.get('Items', [])
            items.sort(key=lambda x: x.get('date_applied', ''), reverse=True)
            
            return {
                'statusCode': 200,
                'headers': cors_headers,
                'body': json.dumps(items)
            }
            
    
        elif http_method == 'POST':
            body = json.loads(event.get('body', '{}'))
            
            item = {
                'application_id': str(uuid.uuid4()),
                'company': body.get('company', 'Unknown'),
                'role': body.get('role', 'Unknown'),
                'url': body.get('url', ''),
                'status': 'Applied',
                'date_applied': datetime.utcnow().isoformat()
            }
            
            table.put_item(Item=item)
            return {
                'statusCode': 200,
                'headers': cors_headers,
                'body': json.dumps({'message': 'Success'})
            }
            
    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'headers': cors_headers,
            'body': json.dumps({'message': 'Internal server error'})
        }