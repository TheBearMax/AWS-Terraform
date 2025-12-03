# ECS Service Configuration
resource "aws_ecs_cluster" "tbm-ecs-cluster" {
  name = "tbm-${var.environment}"
}

# ECS task definition for tbm
resource "aws_ecs_task_definition" "tbm-ecs-task-def" {
  family                   = "tbm-${var.environment}"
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

  # this argument requires a JSON list.
  container_definitions = <<TASK_DEFINITION
  [
    {
      "name": "tbm-external-ui-taskdef",
      "image": "${data.aws_caller_identity.current.account_id}.dkr.ecr.us-east-1.amazonaws.com/${aws_ecr_repository.tbm.name}:tbm-ui-external",
      "cpu": 512,
      "memoryReservation": 512,
      "essential": true,
      "environment": [
        {
          "name": "NODE_ENV",
          "value": "production"
        },
        {
          "name": "REDIRECT_URL",
          "value": "${var.redirectUrl}"
        }
       ],
      "portMappings": [
        {
          "containerPort": 8080,
          "hostPort": 8080,
          "protocol": "tcp"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "${aws_cloudwatch_log_group.tbm-ui-ecs-log-group.name}",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "UI"
        }
      }
    },
    {
      "name": "tbm-external-api-taskdef",
      "image": "${data.aws_caller_identity.current.account_id}.dkr.ecr.us-east-1.amazonaws.com/${aws_ecr_repository.tbm.name}:tbm-api-external",
      "cpu": 512,
      "memoryReservation": 2048,
      "essential": true,
      "environment": [
        {
          "name": "NODE_ENV",
          "value": "production"
        },
        {
          "name": "BASE_URL",
          "value": "https://${var.baseUrl}"
        },
        {
          "name": "BUCKET_NAME",
          "value": "${var.bucket_name}"
        }
      ],
      "portMappings": [
        {
          "containerPort": 3006,
          "hostPort": 3006,
          "protocol": "tcp"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "${aws_cloudwatch_log_group.tbm-api-ecs-log-group.name}",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "API"
        }
      },
      "secrets": [
        {
          "name": "POSTGRES_DATABASE",
          "valueFrom": "${aws_secretsmanager_secret.db_conn.arn}:database::"
        },
        {
          "name": "POSTGRES_HOST",
          "valueFrom": "${aws_secretsmanager_secret.db_conn.arn}:host::"
        },
        {
          "name": "POSTGRES_PORT",
          "valueFrom": "${aws_secretsmanager_secret.db_conn.arn}:port::"
        },
        {
          "name": "POSTGRES_USER",
          "valueFrom": "${aws_secretsmanager_secret.db_conn.arn}:user::"
        },
        {
          "name": "POSTGRES_PASSWORD",
          "valueFrom": "${aws_secretsmanager_secret.db_conn.arn}:password::"
        }
      ]
    }
  ]

TASK_DEFINITION

}

# ECS Service Configuration for tbm
resource "aws_ecs_service" "tbm-ecs-service" {
  name            = "tbm-${var.environment}"
  task_definition = aws_ecs_task_definition.tbm-ecs-task-def.arn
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
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-ui-http.arn
    container_name   = "tbm-external-ui-taskdef"
    container_port   = 8080
  }
  load_balancer {
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-api-http.arn
    container_name   = "tbm-external-api-taskdef"
    container_port   = 3006
  }
  depends_on = [aws_lb_listener.tbm-lb-ln-https]
}

resource "aws_cloudwatch_log_group" "tbm-ui-ecs-log-group" {
  name = "/ecs/tbm-ui-${var.environment}"
}

resource "aws_cloudwatch_log_group" "tbm-api-ecs-log-group" {
  name = "/ecs/tbm-api-${var.environment}"
}
