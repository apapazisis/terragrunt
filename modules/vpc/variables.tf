variable "name" {
  description = "Name prefix for all VPC resources."
  type        = string
}

variable "cidr" {
  description = "CIDR block of the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr, 0))
    error_message = "cidr must be a valid IPv4 CIDR block."
  }
}

variable "azs" {
  description = "Availability zones to create subnets in."
  type        = list(string)
}

variable "public_subnets" {
  description = "CIDR blocks of the public subnets, one per AZ (same order as azs)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnets) == length(var.azs)
    error_message = "public_subnets must have exactly one CIDR per AZ."
  }
}

variable "private_subnets" {
  description = "CIDR blocks of the private subnets, one per AZ (same order as azs)."
  type        = list(string)

  validation {
    condition     = length(var.private_subnets) == length(var.azs)
    error_message = "private_subnets must have exactly one CIDR per AZ."
  }
}

variable "enable_dns_support" {
  description = "Enable DNS resolution in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC."
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  description = "Assign a public IP to instances launched in the public subnets."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Create NAT gateway(s) so the private subnets have outbound internet access."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all AZs (cheaper) instead of one per AZ (highly available)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags for all resources."
  type        = map(string)
  default     = {}
}
