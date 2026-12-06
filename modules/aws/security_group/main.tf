#alb
resource "aws_security_group" "alb" {
  name = "cp-alb-${var.env}"
  tags = {
    Name = "cp-alb-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "alb" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.alb.id
}

resource "aws_vpc_security_group_ingress_rule" "alb" {
  for_each = toset(["0.0.0.0/0"])

  cidr_ipv4         = each.value
  from_port         = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.alb.id
  to_port           = 443
}

# bastion
resource "aws_security_group" "bastion" {
  name = "cp-bastion-${var.env}"
  tags = {
    Name = "cp-bastion-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "bastion" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.bastion.id
}

# slack_metrics_backend
resource "aws_security_group" "slack_metrics_backend" {
  name = "cp-slack-metrics-backend-${var.env}"
  tags = {
    Name = "cp-slack-metrics-backend-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "slack_metrics_backend" {
  for_each = {
    alb = aws_security_group.alb.id
  }

  from_port                    = 8080
  ip_protocol                  = "tcp"
  referenced_security_group_id = each.value
  security_group_id            = aws_security_group.slack_metrics_backend.id
  to_port                      = 8080
}

resource "aws_vpc_security_group_egress_rule" "slack_metrics_backend" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.slack_metrics_backend.id
}

# db_migrator
resource "aws_security_group" "db_migrator" {
  name = "cp-db-migrator-${var.env}"
  tags = {
    Name = "cp-db-migrator-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "db_migrator" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.db_migrator.id
}

# db
resource "aws_security_group" "db" {
  name = "cp-db-${var.env}"
  tags = {
    Env  = var.env
    Name = "cp-db-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "db" {
  for_each = merge({
    bastion               = aws_security_group.bastion.id
    slack_metrics_backend = aws_security_group.slack_metrics_backend.id
    db_migrator           = aws_security_group.db_migrator.id
  })

  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  referenced_security_group_id = each.value
  security_group_id            = aws_security_group.db.id
}

resource "aws_vpc_security_group_egress_rule" "db" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.db.id
}

# nat
resource "aws_security_group" "nat" {
  name = "cp-nat-${var.env}"
  tags = {
    Name = "cp-nat-${var.env}"
  }
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "nat" {
  for_each = toset(var.private_subnet_cidr_blocks)

  cidr_ipv4         = each.value
  description       = "Allow traffic from private subnets"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.nat.id
}

resource "aws_vpc_security_group_egress_rule" "nat" {
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.nat.id
}
