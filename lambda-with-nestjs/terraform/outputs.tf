output "function_name" {
  description = "Name of the Lambda function."

  value = aws_lambda_function.nestjs_lambda.function_name
}

output "bucket_name" {
  description = "Name of the S3 bucket."

  value = aws_s3_bucket.lambda_bucket_server.id
}

output "api_gateway_base_url" {
  description = "Base URL for the HTTP API. Nest is mounted under /backend (e.g. GET {url}/backend/app)."

  value = aws_apigatewayv2_api.nestjs.api_endpoint
}