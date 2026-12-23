locals {
  environment    = "prod"
  aws_account_id = "333333333333" # TODO: replace with your AWS account ID

  vpc_cidr           = "10.30.0.0/16"
  single_nat_gateway = false # one NAT per AZ: survives the loss of an AZ
}
