output "lambda_function_url" {
  description = "Invoke with: curl -sS \"$(terraform output -raw lambda_function_url)?name=test\""
  value       = aws_lambda_function_url.http.function_url
}
