provider "aws" {
  region = "us-east-1"
}

# 1. DynamoDB Table
resource "aws_dynamodb_table" "job_applications" {
  name         = "JobApplications"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "application_id"

  attribute {
    name = "application_id"
    type = "S"
  }
}

# 2. IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "job_tracker_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "lambda_dynamodb_policy" {
  name = "lambda_dynamodb_policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = ["dynamodb:PutItem", "dynamodb:Scan"],
        Effect = "Allow",
        Resource = aws_dynamodb_table.job_applications.arn
      },
      {
        Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Effect = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# 3. Archive Python script for Lambda
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "lambda_function.zip"
}

# 4. Lambda Function
resource "aws_lambda_function" "job_tracker_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "ProcessJobApplication"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.job_applications.name
    }
  }
}

# 5. API Gateway (HTTP API)
resource "aws_apigatewayv2_api" "job_api" {
  name          = "job-tracker-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["content-type"]
  }
}

resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id                 = aws_apigatewayv2_api.job_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.job_tracker_lambda.invoke_arn
  payload_format_version = "2.0"
}

# POST Route for Chrome Extension
resource "aws_apigatewayv2_route" "post_route" {
  api_id    = aws_apigatewayv2_api.job_api.id
  route_key = "POST /apply"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# GET Route for S3 Dashboard
resource "aws_apigatewayv2_route" "get_route" {
  api_id    = aws_apigatewayv2_api.job_api.id
  route_key = "GET /apply"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.job_api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "api_gw_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.job_tracker_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.job_api.execution_arn}/*/*"
}

# Output the API URL
output "api_webhook_url" {
  value = "${aws_apigatewayv2_api.job_api.api_endpoint}/apply"
}