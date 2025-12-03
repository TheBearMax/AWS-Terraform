

## ECS Fargate Task Definition
resource "aws_ecs_task_definition" "tbm_auth_tf" {
  family                   = "tbm-auth-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 2048
  memory                   = 4096
  task_role_arn            = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-instance_arn[0]
  execution_role_arn       = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-task-execution_arn[0]
  tags                     = data.terraform_remote_state.account_base.outputs.tags_financial

  lifecycle {
    # ignore_changes = [image]
    create_before_destroy = true
  }

  # Using a heredoc to work around type conversion issues with values in the nvd_download map
  container_definitions = <<TASK_DEFINITION
  [{
    "name": "tbm-external-auth-taskdef",
    "image": "${data.aws_caller_identity.current.account_id}.dkr.ecr.us-east-1.amazonaws.com/${aws_ecr_repository.tbm_auth.name}:tbm-auth-external",
    "cpu": 512,
    "memoryReservation": 1024,
    "essential": true,
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "${aws_cloudwatch_log_group.tbm-auth-ecs-log-group.name}",
        "awslogs-region": "${var.region}",
        "awslogs-stream-prefix": "AUTH"
      }
    },
    "portMappings": [{
      "containerPort": 8086,
      "hostPort": 8086,
      "protocol": "tcp"
    }],
    "environment": [
      {
        "name"  : "PORT",
        "value" : "8086"
      },
      {
        "name"  : "REALM",
        "value" : "${var.secure_auth_url}"
      },
      {
        "name"  : "AUTH_STATIC_URL",
        "value" : "${var.redirectUrl}"
      },
      {
        "name"  : "VALID_REDIRECT_DOMAINS",
        "value" : "${var.valid_redirect_domains}"
      },
      {
        "name"  : "REDIS_URL",
        "value" : "redis://${aws_elasticache_replication_group.tbm_elasticache_tf.primary_endpoint_address}:6379"
      }
    ],
    "secrets": [
      {
        "name"      : "CLIENT_ID",
        "valueFrom" : "${aws_secretsmanager_secret.auth_secrets.arn}:clientId::"
      },{
        "name"      : "CLIENT_SECRET",
        "valueFrom" : "${aws_secretsmanager_secret.auth_secrets.arn}:clientSecret::"
      }
    ]
  }]
TASK_DEFINITION
}

## ECS Service - Define what tasks to run, how many and how (FARGATE)
resource "aws_ecs_service" "tbm_auth" {
  name            = "tbm-auth-${var.environment}"
  task_definition = aws_ecs_task_definition.tbm_auth_tf.arn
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
      data.terraform_remote_state.infrastructure_base.outputs.security_group_ecs_ingress_tbm,
      data.terraform_remote_state.infrastructure_base.outputs.elasticache_egress_max_redis
    ]
    subnets = [
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az1_id,
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az2_id,
      data.terraform_remote_state.infrastructure_base.outputs.subnets_private_az3_id
    ]

    assign_public_ip = "false"
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-auth-http.arn
    container_name   = "tbm-external-auth-taskdef"
    container_port   = 8086
  }

  depends_on = [aws_lb_listener.tbm-lb-ln-https]
}

resource "aws_cloudwatch_log_group" "tbm-auth-ecs-log-group" {
  name = "/ecs/tbm-auth-${var.environment}"
}
