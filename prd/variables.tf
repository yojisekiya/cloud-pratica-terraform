locals {
  env        = "prd"
  account_id = "268670073412"
  region     = "ap-northeast-1"
  public_subnet_ids = [
    module.aws_subnet.id_public_1a,
    module.aws_subnet.id_public_1c,
  ]
  private_subnet_ids = [
    module.aws_subnet.id_private_1a,
    module.aws_subnet.id_private_1c,
  ]
  private_subnet_cidr_blocks = [
    module.aws_subnet.cidr_block_private_1a,
    module.aws_subnet.cidr_block_private_1c,
  ]
  base_host                         = local.env == "stg" ? "stg.yojisekiya.com" : "yojisekiya.com"
  slack_metrics_host                = "sm.${local.base_host}"
  slack_metrics_api_host            = "sm-api.${local.base_host}"
  slack_metrics_api_v4_host         = "sm-api-v4.${local.base_host}"
  administrator_id                  = "043309350350"
  email_identity                    = "yojisekiya@gmail.com"
  arn_cp_config_bucket              = "arn:aws:s3:::cp-yoji-config-${local.env}"
  amplify_domain_name_slack_metrics = "main.d3ift9olhc45g6.amplifyapp.com"
}
