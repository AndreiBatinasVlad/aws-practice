# Run `npm run build` in ../lambda first so dist/index.js exists.
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = abspath("${path.module}/../lambda/dist/index.js")
  output_path = "${path.module}/index.zip"
}

# 2. The Lambda Function
resource "aws_lambda_function" "ts_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "SimpleLambda"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs20.x"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  memory_size                    = var.lambda_memory_size
  reserved_concurrent_executions = var.lambda_reserved_concurrent_executions
}

# HTTPS endpoint so you can curl without API Gateway (dev only: no auth).
resource "aws_lambda_function_url" "http" {
  function_name      = aws_lambda_function.ts_lambda.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "function_url_public" {
  statement_id           = "AllowPublicFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.ts_lambda.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# 3. IAM Role (Basic)
resource "aws_iam_role" "lambda_role" {
  name = "ts_lambda_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# 4. Attach Logging permissions
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}