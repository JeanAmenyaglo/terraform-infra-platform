module "vpc" {
  source = "../../modules/vpc"

  name               = "platform-staging"
  vpc_cidr           = "10.20.0.0/16"
  public_subnet_cidr = "10.20.1.0/24"
  availability_zone  = "ca-central-1a"
}

module "security_group" {
  source = "../../modules/security-group"

  name   = "platform-staging"
  vpc_id = module.vpc.vpc_id
}

module "web_server" {
  source = "../../modules/ec2-instance"

  name              = "platform-staging"
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.security_group.security_group_id
}