# HTTP API (v2): single integration sends every request to Lambda (Nest + serverless-express).
resource "aws_apigatewayv2_api" "nestjs" {
  name          = "nestjs-lambda-http"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "nestjs_lambda" {
  api_id = aws_apigatewayv2_api.nestjs.id

  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.nestjs_lambda.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# Only /backend and /backend/* invoke the Nest Lambda (not $default).
resource "aws_apigatewayv2_route" "backend" {
  api_id    = aws_apigatewayv2_api.nestjs.id
  route_key = "ANY /backend"
  target    = "integrations/${aws_apigatewayv2_integration.nestjs_lambda.id}"
}

resource "aws_apigatewayv2_route" "backend_proxy" {
  api_id    = aws_apigatewayv2_api.nestjs.id
  route_key = "ANY /backend/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.nestjs_lambda.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.nestjs.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "apigw_invoke" {
  statement_id = "AllowAPIGatewayInvoke"

  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.nestjs_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.nestjs.execution_arn}/*/*"
}
