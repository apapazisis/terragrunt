# ---------------------------------------------------------------------------------------------------------------------
# ROOT TERRAGRUNT CONFIGURATION
# Every unit includes this file. It configures the remote state (S3) and generates the AWS provider.
# ---------------------------------------------------------------------------------------------------------------------

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  project     = "apapazisis"
  environment = local.env_vars.locals.environment
  account_id  = local.env_vars.locals.aws_account_id
  aws_region  = local.region_vars.locals.aws_region
}

# Remote state in S3 with native S3 locking (no DynamoDB table needed).
# The bucket must exist before the first plan: create it once per account with
# `terragrunt backend bootstrap --all` (or pass --backend-bootstrap to run).
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket       = "${local.project}-tfstate-${local.account_id}-${local.aws_region}"
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.aws_region
    encrypt      = false
    use_lockfile = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "aws" {
      region              = "${local.aws_region}"
      allowed_account_ids = ["${local.account_id}"]

      default_tags {
        tags = {
          Project     = "${local.project}"
          Environment = "${local.environment}"
          ManagedBy   = "Terragrunt"
        }
      }
    }
  EOF
}
