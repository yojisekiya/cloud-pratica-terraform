## modules

# vpc
module "aws_vpc" {
  source = "../modules/aws/vpc"
  env    = local.env
}

# subnet
module "aws_subnet" {
  source = "../modules/aws/subnet"
  env    = local.env
  vpc_id = module.aws_vpc.id_cloud_pratica
}

# internet gateway
module "aws_internet_gateway" {
  source = "../modules/aws/internet_gateway"
  env    = local.env
  vpc_id = module.aws_vpc.id_cloud_pratica
}

# route table
module "aws_route_table" {
  source              = "../modules/aws/route_table"
  env                 = local.env
  vpc_id              = module.aws_vpc.id_cloud_pratica
  internet_gateway_id = module.aws_internet_gateway.id_cloud_pratica
  # nat_network_interface_id = module.aws_ec2.network_interface_id_nat_1a
  nat_network_interface_id = null
  private_subnet_ids       = local.private_subnet_ids
  public_subnet_ids        = local.public_subnet_ids
}

# security group
module "aws_security_group" {
  source                     = "../modules/aws/security_group"
  vpc_id                     = module.aws_vpc.id_cloud_pratica
  private_subnet_cidr_blocks = local.private_subnet_cidr_blocks
  env                        = local.env
}

# route53
module "aws_route53_yojisekiya_com" {
  source    = "../modules/aws/route53_unit"
  env       = local.env
  zone_name = local.base_host
  records = [
    # {
    #   name = local.slack_metrics_api_host
    #   type = "A"
    #   alias = {
    #     zone_id                = module.aws_alb.zone_id_ap_northeast_1
    #     name                   = "dualstack.${module.aws_alb.dns_name_main}"
    #     evaluate_target_health = true
    #   }
    # },
    {
      name = local.slack_metrics_host
      type = "A"
      alias = {
        zone_id                = module.aws_cloudfront.zone_id_us_east_1
        name                   = module.aws_cloudfront.domain_name_slack_metrics
        evaluate_target_health = false
      }
    },
    {
      name   = module.aws_acm_yojisekiya_com_ap_northeast_1.validation_record_name
      values = [module.aws_acm_yojisekiya_com_ap_northeast_1.validation_record_value]
      type   = "CNAME"
      ttl    = "300"
    },
  ]
  ses = {
    enable      = true
    dkim_tokens = module.aws_ses.dkim_tokens_cloud_pratica
  }
}

# iam role
module "aws_iam_role" {
  source                            = "../modules/aws/iam_role"
  env                               = local.env
  account_id                        = local.account_id
  allowed_administrator_account_ids = [local.administrator_id]
}

# S3
module "aws_s3" {
  source = "../modules/aws/s3"
  env    = local.env
  slack_metrics = {
    cloudfront_distribution_arn = module.aws_cloudfront.arn_slack_metrics
  }
}

# ecr
module "aws_ecr" {
  source = "../modules/aws/ecr"
  env    = local.env
}

# sqs
module "aws_sqs" {
  source     = "../modules/aws/sqs"
  env        = local.env
  account_id = local.account_id
}

# ses
module "aws_ses" {
  source = "../modules/aws/ses"
  env    = local.env
  cloud_pratica = {
    domain = local.base_host
  }
}

# secrets manager
module "aws_secrets_manager" {
  source = "../modules/aws/secrets_manager"
  env    = local.env
}

# acm_yojisekiya_com_ap_northeast_1
module "aws_acm_yojisekiya_com_ap_northeast_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  region      = "ap-northeast-1"
}

# acm_yojisekiya_com_us_east_1
module "aws_acm_yojisekiya_com_us_east_1" {
  source      = "../modules/aws/acm_unit"
  domain_name = "*.${local.base_host}"
  region      = "us-east-1"
}

# ec2
# module "aws_ec2" {
#   env              = local.env
#   source           = "../modules/aws/ec2"
#   public_subnet_id = module.aws_subnet.id_public_1a
#   bastion = {
#     ami_id               = "ami-0ea878d9a4c82e267" // stg環境で構築した踏み台サーバのAMI ID
#     iam_instance_profile = module.aws_iam_role.instance_profile_cp_bastion
#     security_group_id    = module.aws_security_group.id_bastion
#     volume_size          = 8
#   }
#   nat_1a = {
#     ami_id               = "ami-0239d1c731d4ebd73" // stg環境で構築したNATインスタンスのAMI ID
#     iam_instance_profile = module.aws_iam_role.instance_profile_cp_nat
#     security_group_id    = module.aws_security_group.id_nat
#     volume_size          = 8
#   }
# }

# rds
# module "aws_rds_cp" {
#   source               = "../modules/aws/rds_unit"
#   identifier           = "cloud-pratica-${local.env}"
#   family               = "postgres18"
#   engine_version       = "18.3"
#   instance_class       = "db.t3.micro"
#   subnet_group_name    = "cp-db-subnet-group-${local.env}"
#   parameter_group_name = "default.postgres18"
#   security_group_ids   = [module.aws_security_group.id_rds]
#   private_subnet_ids   = local.private_subnet_ids
# }

# ecs
module "aws_ecs" {
  source = "../modules/aws/ecs"
  env    = local.env
  slack_metrics_api = {
    name                   = "slack-metrics-api-${local.env}"
    task_definition        = module.aws_ecs_task_definition.arn_slack_metrics_api
    enable_execute_command = true
    capacity_provider      = "FARGATE_SPOT"
    target_group_arn       = module.aws_target_group.arn_slack_metrics_api
    security_group_ids     = [module.aws_security_group.id_slack_metrics_backend]
    subnet_ids             = local.private_subnet_ids
  }
}

# ecs task definitions
module "aws_ecs_task_definition" {
  source                               = "../modules/aws/ecs_task_definition"
  env                                  = local.env
  ecs_task_execution_role_arn          = module.aws_iam_role.role_arn_ecs_task_execution
  ecs_task_role_arn_slack_metrics      = module.aws_iam_role.role_arn_cp_slack_metrics_backend
  ecs_task_role_arn_db_migrator        = module.aws_iam_role.role_arn_cp_db_migrator
  secrets_manager_arn_db_main_instance = module.aws_secrets_manager.arn_db_main_instance
  ecr_url_db_migrator                  = "${module.aws_ecr.url_db_migrator}:3e282eb"
  ecr_url_slack_metrics                = "${module.aws_ecr.url_slack_metrics}:3e282eb"
  arn_cp_config_bucket                 = local.arn_cp_config_bucket
  ecs_task_specs = {
    slack_metrics_api = {
      cpu    = 256
      memory = 512
    }
    slack_metrics_batch = {
      cpu    = 256
      memory = 512
    }
    db_migrator = {
      cpu    = 256
      memory = 512
    }
    practice_ecs_calculate = {
      cpu    = 256
      memory = 512
    }
    media_compressor_compress_video = {
      cpu    = 2048
      memory = 4096
    }
    cost_api = {
      cpu    = 512
      memory = 1024
    }
  }
}

# target group
module "aws_target_group" {
  source = "../modules/aws/target_group"
  env    = local.env
  vpc_id = module.aws_vpc.id_cloud_pratica
}

# load balancer
# module "aws_alb" {
#   source = "../modules/aws/alb"
#   env    = local.env
#   cloud_pratica = {
#     security_group_ids                 = [module.aws_security_group.id_alb_cp]
#     subnet_ids                         = local.public_subnet_ids
#     certificate_arn                    = module.aws_acm_yojisekiya_com_ap_northeast_1.arn
#     target_group_arn_slack_metrics_api = module.aws_target_group.arn_slack_metrics_api
#     slack_metrics_api_host             = local.slack_metrics_api_host
#   }
# }

# event bridge scheduler
module "aws_event_bridge_scheduler" {
  source             = "../modules/aws/event_bridge_scheduler"
  env                = local.env
  private_subnet_ids = local.private_subnet_ids
  slack_metrics = {
    iam_role_arn                             = module.aws_iam_role.role_arn_cp_scheduler_slack_metrics
    ecs_cluster_arn                          = module.aws_ecs.ecs_cluster_arn_cloud_pratica_backend
    ecs_task_definition_arn_without_revision = module.aws_ecs_task_definition.arn_without_revision_slack_metrics_batch
    security_group_id                        = module.aws_security_group.id_slack_metrics_backend
  }
  cost_cutter = {
    enable       = true
    iam_role_arn = module.aws_iam_role.role_arn_cp_scheduler_cost_cutter
    ec2_instance_ids = [
      #   module.aws_ec2.id_nat_1a,
      #   module.aws_ec2.id_bastion,
    ]
    ecs_cluster_arn_cloud_pratica_backend = module.aws_ecs.ecs_cluster_arn_cloud_pratica_backend
  }
}

# cloudfront
module "aws_cloudfront" {
  env    = local.env
  source = "../modules/aws/cloudfront"
  slack_metrics = {
    aliases             = ["sm.${local.base_host}"]
    acm_certificate_arn = module.aws_acm_yojisekiya_com_us_east_1.arn
    amplify_domain_name = local.amplify_domain_name_slack_metrics
    s3_domain_name      = module.aws_s3.domain_name_slack_metrics
  }
}
