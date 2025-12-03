## ECS Fargate Task Definition
resource "aws_ecs_task_definition" "tbm_proxy_tf" {
  family                   = "tbm-proxy-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 2048
  memory                   = 4096
  task_role_arn            = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-instance_arn[0]
  execution_role_arn       = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-task-execution_arn[0]
  tags                     = data.terraform_remote_state.account_base.outputs.tags_financial

  # Using a heredoc to work around type conversion issues with values in the nvd_download map
  container_definitions = <<TASK_DEFINITION
  [{
    "name": "tbm-external-proxy-taskdef",
    "image": "${data.aws_caller_identity.current.account_id}.dkr.ecr.us-east-1.amazonaws.com/${aws_ecr_repository.tbm_proxy.name}:tbm-proxy-external",
    "cpu": 512,
    "memoryReservation": 512,
    "essential": true,
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "${aws_cloudwatch_log_group.tbm-proxy-ecs-log-group.name}",
        "awslogs-region": "${var.region}",
        "awslogs-stream-prefix": "PROXY"
      }
    },
    "portMappings": [{
      "containerPort": 3006,
      "hostPort": 3006,
      "protocol": "tcp"
    }],
    "environment": [
      {
        "name"  : "PORT",
        "value" : "3006"
      },
      {
        "name"  : "START_ENV",
        "value" : "${var.environment}"
      },
      {
        "name"  : "BASE_URL",
        "value" : "${var.redirectUrl}"
      },
      {
        "name"  : "APP_TIMEOUT",
        "value" : "${var.proxy_timeout}"
      },
      {
        "name"  : "APP_PROXY_TIMEOUT",
        "value" : "${var.proxy_timeout}"
      },
      {
        "name"  : "STABLE_VALUE_APP",
        "value" : "https://${var.baseUrl}"
      },
      {
        "name"  : "STABLE_VALUE_API",
        "value" : "https://${var.baseUrl}"
      },
      {
        "name"  : "STABLE_VALUE_AUTH",
        "value" : "https://${var.baseUrl}"
      }
    ],
    "secrets": [
    ]
  }]
TASK_DEFINITION
}

## ECS Service - Define what tasks to run, how many and how (FARGATE)
resource "aws_ecs_service" "tbm_proxy" {
  name            = "tbm-proxy-${var.environment}"
  task_definition = aws_ecs_task_definition.tbm_proxy_tf.arn
  propagate_tags  = "TASK_DEFINITION"

  # we can provision/deprovision number of tasks to run using this value
  desired_count = 3
  launch_type   = "FARGATE"
  cluster       = aws_ecs_cluster.tbm-ecs-cluster.id

  deployment_maximum_percent         = "100"
  deployment_minimum_healthy_percent = "50"

  network_configuration {
    security_groups = [
      data.terraform_remote_state.infrastructure_base.outputs.security_group_ingress_external_http,
      data.terraform_remote_state.infrastructure_base.outputs.security_group_ingress_external_https,
      data.terraform_remote_state.infrastructure_base.outputs.security_group_egress_external_https,
      data.terraform_remote_state.infrastructure_base.outputs.security_group_egress_internal_postgres,
      data.terraform_remote_state.infrastructure_base.outputs.security_group_ecs_ingress_tbm
    ]
    subnets = [
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az1_id,
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az2_id,
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az3_id
    ]

    assign_public_ip = "false"
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-proxy-http.arn
    container_name   = "tbm-external-proxy-taskdef"
    container_port   = 3006
  }

  depends_on = [aws_lb_listener.tbm-lb-ln-https]
}

resource "aws_cloudwatch_log_group" "tbm-proxy-ecs-log-group" {
  name = "/ecs/tbm-proxy-${var.environment}"
}
