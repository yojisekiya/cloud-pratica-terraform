terraform {
  backend "s3" {
    bucket = "cp-terraform-yoji-prd"
    key    = "main.tfstate"
    region = "ap-northeast-1"
  }
}
