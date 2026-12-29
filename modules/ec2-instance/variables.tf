variable "name" {
  description = "Prefix used in resource names, for example platform-dev"
  type        = string
}

variable "subnet_id" {
  description = "Subnet to place the server in; comes from the vpc module output"
  type        = string
}

variable "security_group_id" {
  description = "Firewall to attach; comes from the security-group module output"
  type        = string
}

variable "instance_type" {
  description = "Size of the server"
  type        = string
  default     = "t3.micro"
}