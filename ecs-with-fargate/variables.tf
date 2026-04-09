variable "aws_region" {
  type        = string
  description = "AWS region for all resources."
  default     = "eu-central-1"
}

variable "project_name" {
  type        = string
  description = "Prefix for resource names."
  default     = "ecs-fargate-demo"
}

variable "container_image" {
  type        = string
  description = "Full image URI. Default matches ecs-with-ec2; use linux/arm64 with ARM64 Fargate, linux/amd64 with X86_64."
  default     = "829718106396.dkr.ecr.eu-central-1.amazonaws.com/k8s-practice/bati-backend:2026-04-08_4"
}

variable "container_port" {
  type        = number
  description = "Container listen port (must match target group traffic port for IP targets)."
  default     = 3000
}

variable "fargate_cpu" {
  type        = number
  description = "Fargate task CPU units (256 = 0.25 vCPU). Must pair with valid fargate_memory."
  default     = 256

  validation {
    condition     = contains([256, 512, 1024, 2048, 4096], var.fargate_cpu)
    error_message = "fargate_cpu must be 256, 512, 1024, 2048, or 4096."
  }
}

variable "fargate_memory" {
  type        = number
  description = "Fargate task memory (MiB). Must be a valid pair with fargate_cpu (e.g. 256 CPU → 512, 1024, or 2048)."
  default     = 512
}

variable "ecs_service_min_capacity" {
  type        = number
  description = "Minimum tasks (Application Auto Scaling floor; scale-in sets desired to this when CPU < 40%)."
  default     = 1

  validation {
    condition     = var.ecs_service_min_capacity >= 1
    error_message = "ecs_service_min_capacity must be at least 1."
  }
}

variable "ecs_service_max_capacity" {
  type        = number
  description = "Maximum tasks (Application Auto Scaling ceiling)."
  default     = 20

  validation {
    condition     = var.ecs_service_max_capacity >= 1
    error_message = "ecs_service_max_capacity must be at least 1."
  }
}

variable "health_check_path" {
  type        = string
  description = "HTTP path for ALB target group health checks."
  default     = "/health/live"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC IPv4 CIDR; six /24 subnets for eu-central-1a/b/c."
  default     = "10.0.0.0/16"
}

variable "runtime_platform_cpu_architecture" {
  type        = string
  description = "Must match the image: use ARM64 if ecs-with-ec2 uses arm64 AMI + Graviton (e.g. t4g); X86_64 if ecs-with-ec2 uses x86_64 + t3/m5."
  default     = "ARM64"

  validation {
    condition     = contains(["ARM64", "X86_64"], var.runtime_platform_cpu_architecture)
    error_message = "Must be ARM64 or X86_64."
  }
}

variable "runtime_platform_operating_system_family" {
  type        = string
  description = "Fargate OS family."
  default     = "LINUX"

  validation {
    condition     = var.runtime_platform_operating_system_family == "LINUX"
    error_message = "Only LINUX is configured for this stack."
  }
}
