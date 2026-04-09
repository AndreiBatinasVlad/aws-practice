output "alb_dns_name" {
  description = "ALB hostname only (no scheme). Prefer alb_http_url in the browser."
  value       = aws_lb.main.dns_name
}

output "alb_http_url" {
  description = "Full URL with http:// — use this in the browser. HTTPS is not configured; https:// often causes ERR_CONNECTION_TIMED_OUT (port 443 blocked on ALB security group)."
  value       = "http://${aws_lb.main.dns_name}/"
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  value = aws_ecs_service.app.name
}

output "task_definition_family" {
  value = aws_ecs_task_definition.app.family
}

output "aws_region" {
  value = var.aws_region
}

output "caller_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "post_apply_notes" {
  value = <<-EOT
    - Fargate tasks use private subnets + NAT for ECR and logs (assign_public_ip = false).
    - Match runtime_platform_cpu_architecture (ARM64/X86_64) to your container image.
    - Task CPU/memory must be a valid Fargate pair: https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-cpu-memory-error.html
    - iam:PassRole required for task execution and task roles.
    - If ECS or Application Auto Scaling fails, create service-linked roles for ecs.amazonaws.com and ecs.application-autoscaling.amazonaws.com.
    - Service desired_count is managed by Application Auto Scaling (see autoscaling.tf).
    - Open alb_http_url (http://). Chrome may default to https://; we only listen on :80 and the ALB security group allows :80, so https:// can time out.
  EOT
}
