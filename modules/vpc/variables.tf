variable "name" {
  description = "Prefix used in resource names, for example platform-dev"
  type        = string
}

variable "vpc_cidr" {
  description = "IP address range for the whole network, for example 10.10.0.0/16"
  type        = string
}

variable "public_subnet_cidr" {
  description = "IP address range for the public subnet; must sit inside vpc_cidr"
  type        = string
}

variable "availability_zone" {
  description = "AWS zone for the subnet, for example ca-central-1a"
  type        = string
}