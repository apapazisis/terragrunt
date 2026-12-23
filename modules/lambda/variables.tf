variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "source_dir" {
  description = "Absolute path to the folder with the function code. It is zipped on every plan/apply."
  type        = string
}

variable "handler" {
  description = "Function entry point, e.g. handler.lambda_handler."
  type        = string
}

variable "runtime" {
  description = "Lambda runtime, e.g. python3.13 or nodejs22.x."
  type        = string
}

variable "memory_size" {
  description = "Memory in MB (CPU scales with it)."
  type        = number
  default     = 128
}

variable "timeout" {
  description = "Maximum run time in seconds."
  type        = number
  default     = 10
}

variable "environment_variables" {
  description = "Environment variables passed to the function."
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "How long CloudWatch keeps the function logs."
  type        = number
  default     = 14
}

# --- Optional: run inside a VPC (only needed to reach private resources such as RDS) ---

variable "vpc_id" {
  description = "VPC to run the function in. Leave null to run outside any VPC."
  type        = string
  default     = null
}

variable "subnet_ids" {
  description = "Private subnets for the function. Required when vpc_id is set."
  type        = list(string)
  default     = []

  validation {
    condition     = var.vpc_id == null || length(var.subnet_ids) > 0
    error_message = "subnet_ids must not be empty when vpc_id is set."
  }
}

variable "tags" {
  description = "Extra tags for all resources."
  type        = map(string)
  default     = {}
}
