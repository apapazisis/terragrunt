locals {
  environment    = "dev"
  aws_account_id = "111111111111" # TODO: replace with your AWS account ID

  vpc_cidr           = "10.10.0.0/16"
  single_nat_gateway = true # one NAT for all AZs: cheaper, fine for dev
}
