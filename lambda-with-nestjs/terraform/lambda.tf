resource "aws_lambda_function" "nestjs_lambda" {
  filename         = data.archive_file.lambda_bucket_server_zip.output_path
  function_name    = "NestjsLambda"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "main.handler"
  runtime          = "nodejs20.x"
  source_code_hash = data.archive_file.lambda_bucket_server_zip.output_base64sha256

  memory_size                    = var.lambda_memory_size
  reserved_concurrent_executions = var.lambda_reserved_concurrent_executions
}
