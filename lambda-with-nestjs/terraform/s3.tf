# Run `npm run package:lambda` in ../lambda-server first (dist/main.js + production node_modules in dist/).
data "archive_file" "lambda_bucket_server_zip" {
  type = "zip"

  source_dir  = abspath("${path.module}/../lambda-server/dist")
  output_path = "${path.module}/lambda-server.zip"
}

resource "aws_s3_bucket" "lambda_bucket_server" {
  bucket_prefix = "nestjs-lambda-deploy-"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "lambda_bucket_server" {
  bucket = aws_s3_bucket.lambda_bucket_server.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "lambda_bucket_server_zip" {
  bucket = aws_s3_bucket.lambda_bucket_server.id

  key    = "lambda-server.zip"
  source = data.archive_file.lambda_bucket_server_zip.output_path

  etag = filemd5(data.archive_file.lambda_bucket_server_zip.output_path)
}