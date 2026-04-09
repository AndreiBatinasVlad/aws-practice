# Service task count: step scaling on ECS service Average CPUUtilization (AWS/ECS).

resource "aws_appautoscaling_target" "ecs_service" {
  max_capacity       = var.ecs_service_max_capacity
  min_capacity       = var.ecs_service_min_capacity
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  depends_on = [aws_ecs_service.app]
}

# CPU > 50%: breach 0–30 (i.e. CPU < 80%) → +2 tasks; breach ≥ 30 (CPU ≥ 80%) → +5 tasks.
resource "aws_appautoscaling_policy" "ecs_service_scale_out" {
  name               = "${var.project_name}-ecs-svc-scale-out"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs_service.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_service.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_service.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 30
    metric_aggregation_type = "Average"

    step_adjustment {
      metric_interval_lower_bound = 0
      metric_interval_upper_bound = 30
      scaling_adjustment          = 2
    }
    step_adjustment {
      metric_interval_lower_bound = 30
      scaling_adjustment          = 5
    }
  }
}

# CPU < 40%: set desired task count to min (one task when min_capacity = 1).
resource "aws_appautoscaling_policy" "ecs_service_scale_in" {
  name               = "${var.project_name}-ecs-svc-scale-in"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs_service.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_service.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_service.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ExactCapacity"
    cooldown                = 60
    metric_aggregation_type = "Average"

    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = var.ecs_service_min_capacity
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_service_cpu_high" {
  alarm_name          = "${var.project_name}-ecs-svc-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 50
  treat_missing_data  = "notBreaching"

  metric_name = "CPUUtilization"
  namespace   = "AWS/ECS"
  period      = 60
  statistic   = "Average"

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.app.name
  }

  alarm_description = "Step scale out when average service CPU > 50%"
  alarm_actions     = [aws_appautoscaling_policy.ecs_service_scale_out.arn]
}

resource "aws_cloudwatch_metric_alarm" "ecs_service_cpu_low" {
  alarm_name          = "${var.project_name}-ecs-svc-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 40
  treat_missing_data  = "notBreaching"

  metric_name = "CPUUtilization"
  namespace   = "AWS/ECS"
  period      = 60
  statistic   = "Average"

  dimensions = {
    ClusterName = aws_ecs_cluster.main.name
    ServiceName = aws_ecs_service.app.name
  }

  alarm_description = "Step scale in when average service CPU < 40%"
  alarm_actions     = [aws_appautoscaling_policy.ecs_service_scale_in.arn]
}
