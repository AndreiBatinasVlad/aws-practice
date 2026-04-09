variable "lambda_memory_size" {
  type        = number
  description = "Lambda memory in MB (128–10240, multiple of 64). More memory also increases CPU proportionally."
  default     = 256

  validation {
    condition     = var.lambda_memory_size >= 128 && var.lambda_memory_size <= 10240 && var.lambda_memory_size % 64 == 0
    error_message = "lambda_memory_size must be 128–10240 and a multiple of 64."
  }
}

variable "lambda_reserved_concurrent_executions" {
  type        = number
  description = <<-EOT
    Reserved concurrency for this function only (caps max parallel invocations).
    Use -1 for no dedicated reservation (share the account unreserved pool).
    Use 0 to throttle all invocations (function cannot run).
    Use a positive integer to guarantee capacity and cap this function's scale.
  EOT
  default     = -1

  validation {
    condition     = var.lambda_reserved_concurrent_executions == -1 || var.lambda_reserved_concurrent_executions >= 0
    error_message = "lambda_reserved_concurrent_executions must be -1 or a non-negative integer."
  }
}
