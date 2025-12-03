locals {
  tbm-alb-load-balancer = "max-tbm-alb-${var.environment}"
}
resource "aws_lb" "tbm-alb" {
  name               = local.tbm-alb-load-balancer
  internal           = false
  load_balancer_type = "application"
  idle_timeout       = 900
  security_groups = [
    data.terraform_remote_state.infrastructure_base.outputs.security_group_ingress_external_https,
    data.terraform_remote_state.infrastructure_base.outputs.security_group_egress_internal_http,
    data.terraform_remote_state.infrastructure_base.outputs.security_group_egress_external_http,
    data.terraform_remote_state.infrastructure_base.outputs.security_group_alb_egress_tbm
  ]
  subnets = [
    data.terraform_remote_state.infrastructure_base.outputs.subnets_public_az1_id,
    data.terraform_remote_state.infrastructure_base.outputs.subnets_public_az2_id,
    data.terraform_remote_state.infrastructure_base.outputs.subnets_public_az3_id
  ]

  access_logs {
    bucket  = local.tbm-log-bucket-name
    prefix  = "tbm-alb"
    enabled = true
  }

  tags = merge(
    local.common-tags,
    {
      "Name" = local.tbm-alb-load-balancer
    }
  )
}

## Target Group -- Tie Load Balancer to ip of Fargate Service, test healthy
resource "aws_lb_target_group" "tbm-lb-trgt-grp-ui-http" {
  vpc_id      = data.terraform_remote_state.infrastructure_base.outputs.vpc_id
  name        = "max-tbm-ui-http-${var.environment}"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  tags = merge(
    local.common-tags,
    {
      "Name" = "tbm-http-${var.environment}"
    }
  )

  health_check {
    interval            = 30
    path                = "/"
    port                = 8080
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_target_group" "tbm-lb-trgt-grp-api-http" {
  vpc_id      = data.terraform_remote_state.infrastructure_base.outputs.vpc_id
  name        = "max-tbm-api-http-${var.environment}"
  port        = 3006
  protocol    = "HTTP"
  target_type = "ip"
  tags = merge(
    local.common-tags,
    {
      "Name" = "tbm-http-${var.environment}"
    }
  )

  health_check {
    interval            = 30
    path                = "/api/v1/healthCheck"
    port                = 3006
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_target_group" "tbm-lb-trgt-grp-auth-http" {
  vpc_id      = data.terraform_remote_state.infrastructure_base.outputs.vpc_id
  name        = "max-tbm-auth-http-${var.environment}"
  port        = 8086
  protocol    = "HTTP"
  target_type = "ip"
  tags = merge(
    local.common-tags,
    {
      "Name" = "tbm-http-${var.environment}"
    }
  )

  health_check {
    interval            = 30
    path                = "/__auth/version"
    port                = 8086
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "200,403"
  }
}

resource "aws_lb_target_group" "tbm-lb-trgt-grp-proxy-http" {
  vpc_id      = data.terraform_remote_state.infrastructure_base.outputs.vpc_id
  name        = "max-tbm-auth-proxy-http-${var.environment}"
  port        = 3006
  protocol    = "HTTP"
  target_type = "ip"
  tags = merge(
    local.common-tags,
    {
      "Name" = "tbm-http-${var.environment}"
    }
  )

  health_check {
    interval            = 30
    path                = "/"
    port                = 3006
    protocol            = "HTTP"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "301"
  }
}

# resource "aws_load_balancer_policy" "tbm-ssl" {
#  load_balancer_name = "max-tbm-alb-${var.environment}"
#   policy_name        = "tbm-ssl"
#   policy_type_name   = "SSLNegotiationPolicyType"

#   policy_attribute {
#     name  = "ECDHE-ECDSA-AES128-GCM-SHA256"
#     value = "true"
#   }

#   policy_attribute {
#     name  = "Protocol-TLSv1.2"
#     value = "true"
#   }
# }

## Listener Rule -- Load Balancer -> Target Group above
resource "aws_lb_listener" "tbm-lb-ln-https" {
  load_balancer_arn = aws_lb.tbm-alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-FS-1-2-2019-08"
  # 216918778639 account is POC, SDLC needs a certificate also.
  certificate_arn = "arn:aws:acm:${var.region}:${data.aws_caller_identity.current.account_id}:certificate/${var.certificate_arn}"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-proxy-http.arn
  }
  depends_on = [
    aws_lb_target_group.tbm-lb-trgt-grp-proxy-http,
    aws_lb_target_group.tbm-lb-trgt-grp-ui-http,
    aws_lb_target_group.tbm-lb-trgt-grp-api-http,
  ]
}

resource "aws_lb_listener_certificate" "internal" {
  listener_arn    = aws_lb_listener.tbm-lb-ln-https.arn
  certificate_arn = "arn:aws:acm:${var.region}:${data.aws_caller_identity.current.account_id}:certificate/${var.certificate_arn}"
}

# resource "aws_lb_listener_rule" "proxy" {
#   listener_arn = aws_lb_listener.tbm-lb-ln-https.arn
#   priority     = 13

#   action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-proxy-http.arn
#   }

#   # condition {
#   #   host_header {
#   #     values = ["*"]
#   #   }
#   # }
# }

resource "aws_lb_listener_rule" "ui" {
  listener_arn = aws_lb_listener.tbm-lb-ln-https.arn
  priority     = 22

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-ui-http.arn
  }

  condition {
    host_header {
      values = ["${var.baseUrl}"]
    }
  }
}

resource "aws_lb_listener_rule" "api" {
  listener_arn = aws_lb_listener.tbm-lb-ln-https.arn
  priority     = 21
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-api-http.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
  condition {
    host_header {
      values = ["${var.baseUrl}"]
    }
  }
}

resource "aws_lb_listener_rule" "auth" {
  listener_arn = aws_lb_listener.tbm-lb-ln-https.arn
  priority     = 1
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-auth-http.arn
  }
  condition {
    path_pattern {
      values = ["/__auth", "/__auth/*"]
    }
  }

  tags = merge(
    local.common-tags,
    {
      "Name" = "tbm-http-${var.environment}"
    }
  )
}

resource "aws_lb_listener_rule" "proxy" {
  listener_arn = aws_lb_listener.tbm-lb-ln-https.arn
  priority     = 13

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tbm-lb-trgt-grp-proxy-http.arn
  }
  condition {
    path_pattern {
      values = ["/", "/*"]
    }
  }
  condition {
    host_header {
      values = ["${var.redirectUrl}"]
    }
  }
}
