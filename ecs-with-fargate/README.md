# ECS on Fargate (Terraform)

**Same container image defaults as `ecs-with-ec2`** (ECR URI, port `3000`, health path `/health/live`). With the stock EC2 module (**Graviton** `t4g` + **arm64** AMI), keep **`runtime_platform_cpu_architecture = "ARM64"`** here. If you switch EC2 to **x86**, set Fargate to **`X86_64`**.

Same overall idea as `ecs-with-ec2`: **VPC** (3 public + 3 private subnets in `eu-central-1a/b/c`), **internet-facing ALB**, **ECS cluster**, one **Fargate** service behind the ALB, **CloudWatch logs**, **task execution + task IAM roles**, and **Application Auto Scaling** (CPU step scaling) on service desired count.

There is **no EC2**, **no Auto Scaling group**, and **no ECS capacity provider** for instances—Fargate provisions task infrastructure for you.

## Differences from `ecs-with-ec2`

| Topic | EC2 module | This module (Fargate) |
|--------|------------|------------------------|
| Compute | ASG + ECS-optimized AMI | Fargate |
| Networking | `bridge`, dynamic host ports | `awsvpc`, task ENIs |
| Target group | `instance` | **`ip`** (task private IP) |
| Security group | Ephemeral ports to instances | **Fixed `container_port`** to task SG |
| Task CPU/memory | Per-container (soft/hard) | **Task-level** Fargate CPU/memory (valid pairs only) |
| Architecture | Instance type + AMI SSM | **`runtime_platform`** (`ARM64` / `X86_64`) |

## Files

- `vpc.tf`, `alb.tf`, `security_groups.tf`, `iam.tf`, `ecs.tf`, `autoscaling.tf`, `checks.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `providers.tf`

## Apply

```bash
cd ecs-with-fargate
terraform init
terraform apply
```

Use `AWS_PROFILE` (or equivalent) as usual.

**Browser:** Use the **`alb_http_url`** output (`http://…`). There is no HTTPS listener yet; opening **`https://`** often hits **port 443**, which the ALB security group does **not** allow, so you can see **`ERR_CONNECTION_TIMED_OUT`** even when the target group is **healthy** (health checks use ALB → task on :3000, not your browser → ALB).

## Important variables

- **`container_image`** / **`container_port`** — must match what the app listens on; TG uses the same port for IP targets.
- **`fargate_cpu`** / **`fargate_memory`** — must be a [supported combination](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task-cpu-memory-error.html) (default `256` / `512`).
- **`runtime_platform_cpu_architecture`** — **`ARM64`** or **`X86_64`**; image must match (default **ARM64** for Graviton Fargate).
- **`health_check_path`** — default `/health/live`.

## Destroy

```bash
terraform destroy
```
