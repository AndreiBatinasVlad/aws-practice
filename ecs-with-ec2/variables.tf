variable "aws_region" {
  type        = string
  description = "AWS region for all resources."
  default     = "eu-central-1"
}

variable "project_name" {
  type        = string
  description = "Prefix for resource names."
  default     = "ecs-ec2-demo"
}

variable "container_image" {
  type        = string
  description = "Full ECR (or other) image URI for the task. For Graviton (arm64) instances the image must be linux/arm64 (or multi-arch)."
  default     = "829718106396.dkr.ecr.eu-central-1.amazonaws.com/k8s-practice/bati-backend:2026-04-08_4"
}

variable "container_port" {
  type        = number
  description = "Port the container listens on (containerPort in task definition)."
  default     = 3000
}

variable "ecs_asg_min_size" {
  type        = number
  description = "Minimum EC2 instances in the ECS Auto Scaling group. ECS managed scaling will not go below this."
  default     = 1

  validation {
    condition     = var.ecs_asg_min_size >= 0
    error_message = "ecs_asg_min_size must be >= 0."
  }
}

variable "ecs_asg_max_size" {
  type        = number
  description = "Maximum EC2 instances. ECS managed scaling scales the ASG desired count up to this when tasks need capacity."
  default     = 6

  validation {
    condition     = var.ecs_asg_max_size >= 1
    error_message = "ecs_asg_max_size must be at least 1."
  }
}

variable "ecs_service_min_capacity" {
  type        = number
  description = "Minimum tasks for the ECS service (Application Auto Scaling floor; scale-in policy sets desired count to this when CPU < 40%)."
  default     = 1

  validation {
    condition     = var.ecs_service_min_capacity >= 1
    error_message = "ecs_service_min_capacity must be at least 1."
  }
}

variable "ecs_service_max_capacity" {
  type        = number
  description = "Maximum tasks for the ECS service (Application Auto Scaling ceiling)."
  default     = 20

  validation {
    condition     = var.ecs_service_max_capacity >= 1
    error_message = "ecs_service_max_capacity must be at least 1."
  }
}

variable "ecs_instance_cpu_architecture" {
  type        = string
  description = "CPU architecture for the ECS-optimized AMI. Use arm64 with Graviton types (t4g, m7g, …); x86_64 with t3, m5, c5, …"
  default     = "arm64"

  validation {
    condition     = contains(["arm64", "x86_64"], var.ecs_instance_cpu_architecture)
    error_message = "ecs_instance_cpu_architecture must be arm64 or x86_64."
  }
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for ECS container instances (e.g. t4g.micro for ARM Graviton, t3.medium for x86)."
  default     = "t4g.micro"
}

variable "health_check_path" {
  type        = string
  description = "HTTP path for ALB target group health checks."
  default     = "/health/live"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC IPv4 CIDR. Derives six /24 subnets (three public, three private) for eu-central-1a/b/c."
  default     = "10.0.0.0/16"
}
