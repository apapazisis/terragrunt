locals {
  environment    = "stage"
  aws_account_id = "222222222222" # TODO: replace with your AWS account ID

  vpc_cidr           = "10.20.0.0/16"
  single_nat_gateway = true # one NAT for all AZs: cheaper, fine for stage
}
