locals {
  env                    = "stg"
  account_id             = "742248953342"
  region                 = "ap-northeast-1"
  base_host              = local.env == "stg" ? "stg.yojisekiya.com" : "yojisekiya.com"
  slack_metrics_api_host = "sm-api.${local.base_host}"
  arn_cp_config_bucket   = "$arn:aws:s3:::cp-yoji-config-${local.env}"
  public_subnet_ids = [
    module.aws_subnet.id_public_1a,
    module.aws_subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.aws_subnet.id_private_1a,
    module.aws_subnet.id_private_1c,
  ]
  nat_network_interface_id = module.aws_ec2.network_interface_id_nat_1a
  alb_cidr_ipv4s = [
    "0.0.0.0/0",
  ]
  db_security_group_ids = {
    slack_metrics_backend = "sg-0999d2a144e319edf"
    bastion               = "sg-060eadaffa92ddd9d"
    db_migrator           = "sg-0b1474357b7c9b6b1"
  }
  nat_cidr_blocks = [
    "10.0.128.0/18",
    "10.0.192.0/18"
  ]
  referenced_security_group_ids = {
    alb = "sg-06673ff41409ae988"
  }
  secrets_manager_arn = "arn:aws:secretsmanager:${local.region}:${local.account_id}:secret:db-main-instance-${local.env}-kYBcCp"
  email_identity      = "yojisekiya@gmail.com"
  iam_policy_arns = {
    task_execution = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    ssm_core       = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    s3             = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
    cloudwatch     = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
    administrator  = "arn:aws:iam::aws:policy/AdministratorAccess"
  }
  ssm_core_policy_attachments = {
    ssm_core = local.iam_policy_arns.ssm_core
  }
  ecs_task_execution_policy_attachments = {
    task_execution = local.iam_policy_arns.task_execution
    s3             = local.iam_policy_arns.s3
    cloudwatch     = local.iam_policy_arns.cloudwatch
    secret_manager = "arn:aws:iam::${local.account_id}:policy/secrets-manager-read-${local.env}"
  }
  cp_slack_metrics_backend_policy_attachments = {
    ssm_core   = local.iam_policy_arns.ssm_core
    cloudwatch = local.iam_policy_arns.cloudwatch
    s3         = "arn:aws:iam::${local.account_id}:policy/s3-read-${local.env}"
    ses        = "arn:aws:iam::${local.account_id}:policy/ses-send-email-${local.env}"
    sqs        = "arn:aws:iam::${local.account_id}:policy/sqs-read-write-${local.env}"
  }
  cp_slack_metrics_client_policy_attachments = {
    cloud_watch_logs_write = "arn:aws:iam::${local.account_id}:policy/cloud-watch-logs-write-${local.env}"
  }
  cp_scheduler_slack_metrics_policy_attachments = {
    batch_submit_job      = "arn:aws:iam::${local.account_id}:policy/batch-submit-job-${local.env}"
    ecs_run_task          = "arn:aws:iam::${local.account_id}:policy/ecs-run-task-${local.env}"
    lambda_invoke         = "arn:aws:iam::${local.account_id}:policy/lambda-invoke-${local.env}"
    pass_role_to_ecs_task = "arn:aws:iam::${local.account_id}:policy/pass-role-to-ecs-task-${local.env}"
  }
  cp_scheduler_cost_cutter_policy_attachments = {
    rds_start_stop = "arn:aws:iam::${local.account_id}:policy/rds-start-stop-${local.env}"
    ec2_start_stop = "arn:aws:iam::${local.account_id}:policy/ec2-start-stop-${local.env}"
    ecs_write      = "arn:aws:iam::${local.account_id}:policy/ecs-write-${local.env}"
  }
  administrator_policy_attachments = {
    administrator = local.iam_policy_arns.administrator
  }
  slack_metrics_api = {
    name               = "slack-metrics-api-${local.env}"
    target_group_arn   = "arn:aws:elasticloadbalancing:${local.region}:${local.account_id}:targetgroup/slack-metrics-api-${local.env}/f6c44e40b672957d"
    subnet_ids         = local.private_subnet_ids
    task_definition    = module.aws_ecs_task_definition.arn_slack_metrics_api
    capacity_provider  = "FARGATE_SPOT"
    security_group_ids = [module.aws_security_group.id_slack_metrics_backend]
    service_namespace  = "ecs"
  }
}
