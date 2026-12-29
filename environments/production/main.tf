module "vpc" {
  source = "../../modules/vpc"

  name               = "platform-prod"
  vpc_cidr           = "10.30.0.0/16"
  public_subnet_cidr = "10.30.1.0/24"
  availability_zone  = "ca-central-1a"
}

module "security_group" {
  source = "../../modules/security-group"

  name   = "platform-prod"
  vpc_id = module.vpc.vpc_id
}

module "web_server" {
  source = "../../modules/ec2-instance"

  name              = "platform-prod"
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.security_group.security_group_id
}
