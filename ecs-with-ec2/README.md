# ECS on EC2 (Terraform)

This folder provisions a **self-managed Amazon ECS cluster on EC2** in **eu-central-1** (by default): VPC networking, an **Application Load Balancer**, an **Auto Scaling Group** of **ECS-optimized** instances, an **ECS cluster** with a **capacity provider**, one **ECS service** running your container image, and **IAM** roles for the instance, task execution, and application (task) access to AWS APIs.

It is intended as a working reference for **EC2 launch type** (not Fargate), with **bridge** networking and **dynamic host ports** behind the ALB.

## What gets created

| Area | Resources |
|------|-----------|
| **Network** (`vpc.tf`) | VPC, 3 public + 3 private `/24` subnets (`eu-central-1a/b/c`), Internet Gateway, single NAT Gateway, route tables |
| **Load balancing** (`alb.tf`) | Internet-facing ALB, HTTP :80 listener, target group (instance targets) |
| **Security** (`security_groups.tf`) | ALB SG (ingress TCP 80), ECS instance SG (ALB → ephemeral ports 32768–65535 for dynamic mapping) |
| **IAM** (`iam.tf`) | Instance role + profile (ECS agent + SSM), task **execution** role (ECR + logs), task **role** (for app SDK calls—attach policies as needed) |
| **EC2 capacity** (`ec2_autoscaling.tf`) | ECS-optimized AL2023 AMI (SSM), launch template, Auto Scaling Group in private subnets |
| **ECS** (`ecs.tf`) | Cluster, CloudWatch log group, task definition, capacity provider (ASG-backed), cluster default strategy, service with ALB attachment |
| **Task scaling** (`autoscaling.tf`) | Application Auto Scaling target + **step scaling** on service **CPUUtilization** (scale out / scale in) + CloudWatch alarms |
| **Guards** (`checks.tf`) | Assertions (e.g. VPC big enough for 6 `/24`s, ASG min ≤ max, service min ≤ max) |

## File layout

- `versions.tf`, `providers.tf` — Terraform and AWS provider constraints
- `variables.tf` — input variables
- `outputs.tf` — ALB DNS, cluster/service names, hints
- `vpc.tf`, `alb.tf`, `security_groups.tf`, `iam.tf`
- `ec2_autoscaling.tf` — EC2 / ASG (kept separate from ECS service definitions)
- `ecs.tf` — ECS cluster, task definition, capacity provider, service
- `autoscaling.tf` — ECS **service** desired-count scaling (not the ASG definition)

## Prerequisites

- Terraform **≥ 1.5** (uses `check` blocks)
- AWS credentials (e.g. `AWS_PROFILE`, SSO, or keys)
- IAM permissions to create VPC, EC2, ECS, ELB, IAM roles, Auto Scaling, CloudWatch, Application Auto Scaling
- **`iam:PassRole`** for the **task execution** and **task** roles when ECS creates/updates the service
- Container image **architecture** must match the instance type (default is **Graviton** `t4g.micro` → **linux/arm64** or multi-arch image)

## Usage

```bash
cd ecs-with-ec2
terraform init
terraform plan
terraform apply
```

Use a named AWS profile:

```bash
export AWS_PROFILE=your-profile
terraform apply
```

After apply, open the app at **`http://<alb_dns_name>`** (port 80). See `outputs.tf` for `alb_dns_name` and names for CLI use.

### Useful AWS CLI examples

```bash
# Force a new deployment (same task definition revision)
aws ecs update-service --cluster <cluster-name> --service <service-name> \
  --force-new-deployment --region eu-central-1
```

## Key variables

| Variable | Purpose |
|----------|---------|
| `aws_region` | AWS region (default `eu-central-1`) |
| `project_name` | Prefix for resource names |
| `container_image` | Full image URI (default ECR backend image) |
| `container_port` | Container listen port in the task definition |
| `ecs_instance_cpu_architecture` | `arm64` or `x86_64` — must match SSM AMI path and instance family |
| `instance_type` | EC2 type (default `t4g.micro`) |
| `vpc_cidr` | VPC CIDR; six `/24` subnets are derived from it |
| `ecs_asg_min_size` / `ecs_asg_max_size` | ASG bounds; **ECS capacity provider managed scaling** adjusts **desired** instance count inside this range |
| `ecs_service_min_capacity` / `ecs_service_max_capacity` | Bounds for **Application Auto Scaling** of **service task count** |
| `health_check_path` | ALB target group health check path (default `/health/live`) |

Override in `terraform.tfvars` or `-var` / `TF_VAR_*`.

## Scaling model (two layers)

1. **Tasks (containers)** — `autoscaling.tf` scales **`DesiredCount`** for the ECS service using **CloudWatch `CPUUtilization`** and **step scaling** policies. This is **not** ALB request-based unless you add that separately.
2. **EC2 instances** — The **capacity provider** links the ASG to ECS; **managed scaling** on the provider changes ASG **desired capacity** so enough **CPU/RAM** exists to place tasks, within `ecs_asg_min_size` / `ecs_asg_max_size`.

The ECS service uses `lifecycle { ignore_changes = [desired_count] }` so Terraform does not fight Application Auto Scaling. The ASG uses `ignore_changes` on `desired_capacity` so Terraform does not fight capacity-provider scaling.

## IAM roles (summary)

- **Instance role** — EC2 host: ECS agent + optional SSM Session Manager.
- **Task execution role** — ECS pulling images, writing `awslogs`, etc.
- **Task role** — Credentials for **your application** (SDK); add `aws_iam_role_policy` / attachments on `aws_iam_role.ecs_task` as needed.

## Operational notes

- ECS **capacity provider names** cannot start with `aws`, `ecs`, or `fargate`; this module uses a prefix like `asg-${project_name}-cp`.
- If service creation fails on a **missing service-linked role** for ECS or Application Auto Scaling, see the `post_apply_notes` output or AWS docs for `create-service-linked-role`.
- If the ECR image lives in **another account**, configure repository policy and any extra IAM for pulls.
- Commit **`.terraform.lock.hcl`** with the module for reproducible provider versions.

## Destroy

```bash
terraform destroy
```

Empty dependent resources (e.g. target group deregistration) can take a short time before subnets/VPC delete cleanly.
