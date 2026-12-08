locals {
  env                       = "stg"
  account_id                = "742248953342"
  region                    = "ap-northeast-1"
  base_host                 = local.env == "stg" ? "stg.yojisekiya.com" : "yojisekiya.com"
  slack_metrics_host        = "sm.${local.base_host}"
  slack_metrics_api_host    = "sm-api.${local.base_host}"
  slack_metrics_api_v4_host = "sm-api-v4.${local.base_host}"
  arn_cp_config_bucket      = "$arn:aws:s3:::cp-yoji-config-${local.env}"
  public_subnet_ids = [
    module.aws_subnet.id_public_1a,
    module.aws_subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.aws_subnet.id_private_1a,
    module.aws_subnet.id_private_1c,
  ]
  nat_network_interface_id = module.aws_ec2.network_interface_id_nat_1a
  private_subnet_cidr_blocks = [
    module.aws_subnet.cidr_block_private_1a,
    module.aws_subnet.cidr_block_private_1c,
  ]
  secrets_manager_arn = "arn:aws:secretsmanager:${local.region}:${local.account_id}:secret:db-main-instance-${local.env}-kYBcCp"
  email_identity      = "yojisekiya@gmail.com"
  administrator_id    = "043309350350"
  slack_metrics_api = {
    name               = "slack-metrics-api-${local.env}"
    target_group_arn   = "arn:aws:elasticloadbalancing:${local.region}:${local.account_id}:targetgroup/slack-metrics-api-${local.env}/f6c44e40b672957d"
    subnet_ids         = local.private_subnet_ids
    task_definition    = module.aws_ecs_task_definition.arn_slack_metrics_api
    capacity_provider  = "FARGATE_SPOT"
    security_group_ids = [module.aws_security_group.id_slack_metrics_backend]
    service_namespace  = "ecs"
  }
  amplify_domain_name_slack_metrics = "develop.dc6aqf8yivlbn.amplifyapp.com"
}
