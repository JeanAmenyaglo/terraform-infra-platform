variable "name" {
  description = "Prefix used in resource names, for example platform-dev"
  type        = string
}

variable "vpc_id" {
  description = "ID of the network this firewall belongs to; comes from the vpc module output"
  type        = string
}