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
  base_host        = local.env == "stg" ? "stg.yojisekiya.com" : "yojisekiya.com"
  administrator_id = "043309350350"
  email_identity   = "yojisekiya@gmail.com"
}
