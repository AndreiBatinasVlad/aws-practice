# EC2 capacity for ECS: ECS-optimized AMI, launch template, Auto Scaling group.

locals {
  ecs_optimized_ami_ssm_name = (
    var.ecs_instance_cpu_architecture == "arm64"
    ? "/aws/service/ecs/optimized-ami/amazon-linux-2023/arm64/recommended"
    : "/aws/service/ecs/optimized-ami/amazon-linux-2023/recommended"
  )
}

data "aws_ssm_parameter" "ecs_optimized_ami" {
  name = local.ecs_optimized_ami_ssm_name
}

locals {
  ecs_ami_id = jsondecode(data.aws_ssm_parameter.ecs_optimized_ami.insecure_value).image_id
}

resource "aws_launch_template" "ecs" {
  name_prefix   = "${var.project_name}-ecs-"
  image_id      = local.ecs_ami_id
  instance_type = var.instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.ecs_instance.name
  }

  vpc_security_group_ids = [aws_security_group.ecs_instances.id]

  user_data = base64encode(<<-EOT
    #!/bin/bash
    echo ECS_CLUSTER=${aws_ecs_cluster.main.name} >> /etc/ecs/ecs.config
  EOT
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-ecs-instance"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "ecs" {
  name                      = "${var.project_name}-ecs-asg"
  vpc_zone_identifier       = aws_subnet.private[*].id
  health_check_type         = "EC2"
  health_check_grace_period = 300

  min_size         = var.ecs_asg_min_size
  max_size         = var.ecs_asg_max_size
  desired_capacity = var.ecs_asg_min_size

  launch_template {
    id      = aws_launch_template.ecs.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-ecs-asg"
    propagate_at_launch = false
  }

  tag {
    key                 = "AmazonECSManaged"
    value               = "true"
    propagate_at_launch = false
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
