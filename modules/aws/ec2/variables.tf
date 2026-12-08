variable "env" {
  type = string
}
variable "public_subnet_id" {
  type = string
}

variable "bastion" {
  type = object({
    ami_id               = optional(string, "ami-0b4d2909a55ed2c78")
    iam_instance_profile = string
    security_group_id    = string
  })
}

variable "nat_1a" {
  type = object({
    ami_id               = optional(string, "ami-0b4d2909a55ed2c78")
    iam_instance_profile = string
    security_group_id    = string
  })
}
