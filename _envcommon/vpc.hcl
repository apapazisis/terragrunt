# ---------------------------------------------------------------------------------------------------------------------
# COMMON VPC CONFIGURATION
# Shared by every environment. Environment-specific values come from env.hcl / region.hcl,
# and each unit can override any input in its own terragrunt.hcl.
# ---------------------------------------------------------------------------------------------------------------------

# Local module in this repo. The "//" tells Terragrunt to copy the whole modules/ folder into its cache.
terraform {
  source = "${dirname(find_in_parent_folders("root.hcl"))}/modules//vpc"
}

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  environment = local.env_vars.locals.environment
  vpc_cidr    = local.env_vars.locals.vpc_cidr
  azs         = local.region_vars.locals.azs

  # /16 VPC -> private /20 subnets (10.x.0.0, 10.x.16.0, 10.x.32.0) and public /24 subnets (10.x.48.0, 10.x.49.0, ...)
  private_subnets = [for i, az in local.azs : cidrsubnet(local.vpc_cidr, 4, i)]
  public_subnets  = [for i, az in local.azs : cidrsubnet(local.vpc_cidr, 8, 48 + i)]
}

inputs = {
  name = "${local.environment}-vpc"
  cidr = local.vpc_cidr
  azs  = local.azs

  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  enable_dns_support   = true
  enable_dns_hostnames = true

  # NAT gateway so private subnets have outbound internet access.
  enable_nat_gateway = true
  single_nat_gateway = local.env_vars.locals.single_nat_gateway
}
