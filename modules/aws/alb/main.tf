# load balancer
resource "aws_lb" "cloud_pratica" {
  name               = "cp-alb-${var.env}"
  idle_timeout       = 60
  internal           = false
  ip_address_type    = "ipv4"
  load_balancer_type = "application"
  security_groups    = var.cloud_pratica.security_group_ids
  subnets            = var.cloud_pratica.subnet_ids
}

# listener
resource "aws_lb_listener" "cp_https" {
  certificate_arn   = var.cloud_pratica.certificate_arn
  load_balancer_arn = aws_lb.cloud_pratica.arn
  port              = 443
  protocol          = "HTTPS"

  default_action {
    order = 1
    type  = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      status_code  = "403"
      message_body = "403 forbidden"
    }
  }
}

# listener rule
resource "aws_lb_listener_rule" "slack_metrics_api" {
  listener_arn = aws_lb_listener.cp_https.arn

  action {
    type  = "forward"
    order = 1

    forward {
      target_group {
        arn = var.cloud_pratica.target_group_arn_slack_metrics_api
      }
      stickiness {
        enabled  = false
        duration = 3600
      }
    }
  }

  condition {
    host_header {
      values = [var.cloud_pratica.slack_metrics_api_host]
    }
  }

  tags = {
    Name = "slack-metrics-api"
  }
}
