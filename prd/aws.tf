## modules

# vpc
module "aws_vpc" {
  source = "../modules/aws/vpc"
  env    = local.env
}
