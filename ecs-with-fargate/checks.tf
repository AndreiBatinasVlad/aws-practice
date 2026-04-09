check "vpc_large_enough_for_subnets" {
  assert {
    condition = (
      local.subnet_newbits >= 1 &&
      pow(2, local.subnet_newbits) >= 6
    )
    error_message = "vpc_cidr is too small for six /24 subnets. Use e.g. 10.0.0.0/16."
  }
}

check "ecs_service_min_max" {
  assert {
    condition     = var.ecs_service_max_capacity >= var.ecs_service_min_capacity
    error_message = "ecs_service_max_capacity must be >= ecs_service_min_capacity."
  }
}
