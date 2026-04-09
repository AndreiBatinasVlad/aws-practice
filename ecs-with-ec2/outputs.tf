output "alb_dns_name" {
  description = "Open this hostname in a browser to reach the service (HTTP on port 80)."
  value       = aws_lb.main.dns_name
}

output "ecs_cluster_name" {
  description = "ECS cluster name for CLI / console."
  value       = aws_ecs_cluster.main.name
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
  description = "Account running Terraform. ECR image account must allow pulls from this account if they differ."
  value       = data.aws_caller_identity.current.account_id
}

output "post_apply_notes" {
  description = "Operational hints."
  value       = <<-EOT
    - If aws_ecs_service fails with a service-linked role error, run once:
      aws iam create-service-linked-role --aws-service-name ecs.amazonaws.com
    - Terraform apply needs iam:PassRole for the task execution role used by ECS.
    - Container image is in account 829718106396; if caller_account_id differs, add an ECR repository policy and any extra IAM policy on the task execution role for ecr:BatchGetImage / GetDownloadUrlForLayer on that repository.
    - Default health_check_path is /health/live; override if your app uses another liveness path or status codes outside 200-399.
    - ECS service desired task count is managed by step scaling; set bounds with ecs_service_min_capacity and ecs_service_max_capacity. If Application Auto Scaling fails to register, create the SLR: aws iam create-service-linked-role --aws-service-name ecs.application-autoscaling.amazonaws.com
  EOT
}
