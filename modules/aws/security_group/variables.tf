variable "env" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_cidr_blocks" {
  type = list(string)
}

output "id_bastion" {
  value = aws_security_group.bastion.id
}

output "id_nat" {
  value = aws_security_group.nat.id
}
