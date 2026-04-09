check "ecs_asg_min_max" {
  assert {
    condition     = var.ecs_asg_max_size >= var.ecs_asg_min_size
    error_message = "ecs_asg_max_size must be greater than or equal to ecs_asg_min_size."
  }
}

check "ecs_service_min_max" {
  assert {
    condition     = var.ecs_service_max_capacity >= var.ecs_service_min_capacity
    error_message = "ecs_service_max_capacity must be greater than or equal to ecs_service_min_capacity."
  }
}

check "vpc_large_enough_for_subnets" {
  assert {
    condition = (
      local.subnet_newbits >= 1 &&
      pow(2, local.subnet_newbits) >= 6
    )
    error_message = "vpc_cidr is too small to fit six /24 subnets inside this VPC. Use a wider block (e.g. 10.0.0.0/16)."
  }
}
