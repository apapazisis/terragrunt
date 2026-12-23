# ---------------------------------------------------------------------------------------------------------------------
# COMMON CONFIGURATION FOR THE "hello" LAMBDA FUNCTION
# Uses the generic modules/lambda module. Code lives in src/hello. Runs in the private subnets of the VPC unit.
# ---------------------------------------------------------------------------------------------------------------------

terraform {
  source = "${local.repo_root}/modules//lambda"
}

locals {
  repo_root   = dirname(find_in_parent_folders("root.hcl"))
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_vars.locals.environment
}

# The VPC unit next to this one (../vpc). Terragrunt applies it first and passes its outputs here.
dependency "vpc" {
  config_path = "${get_terragrunt_dir()}/../vpc"

  # Placeholder values so `plan` works before the VPC exists. Never used for apply.
  mock_outputs = {
    vpc_id             = "vpc-00000000000000000"
    private_subnet_ids = ["subnet-00000000000000001", "subnet-00000000000000002", "subnet-00000000000000003"]
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

inputs = {
  function_name = "${local.environment}-hello"
  source_dir    = "${local.repo_root}/src/hello"
  handler       = "handler.lambda_handler"
  runtime       = "python3.13"

  environment_variables = {
    ENVIRONMENT = local.environment
  }

  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.outputs.private_subnet_ids
}
