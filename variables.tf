# ---------- Identity / naming ----------
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "company" {
  type = string
}

variable "employee_id" {
  type = string
}

variable "project" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project))
    error_message = "Project must be lowercase and may contain numbers and hyphens only."
  }
}

variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
  validation {
    condition     = var.aws_region == "ap-southeast-2"
    error_message = "aws_region must be ap-southeast-2 (the only region allowed for this account)."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
  validation {
    condition     = var.environment != "prod" || contains(keys(var.tags), "DataClass")
    error_message = "Prod requires the stricter tag DataClass."
  }
}

# ---------- Feature flags ----------
variable "enable_versioning" {
  type    = bool
  default = false
}

variable "enable_dynamodb" {
  type    = bool
  default = true
}

variable "enable_iam_role" {
  type    = bool
  default = true
}

variable "enable_ssm_parameters" {
  type    = bool
  default = true
}

variable "enable_cloudwatch_logs" {
  type    = bool
  default = true
}

variable "enable_lifecycle_rule" {
  type    = bool
  default = true
}

variable "enable_ec2_test_instance" {
  type    = bool
  default = false
  validation {
    condition     = !(var.environment == "prod" && var.enable_ec2_test_instance)
    error_message = "EC2 test instance must never be enabled in prod."
  }
}

variable "prevent_destroy" {
  type    = bool
  default = false
  validation {
    condition     = var.environment != "prod" || var.prevent_destroy
    error_message = "prevent_destroy must be true in prod."
  }
}

# ---------- Settings ----------
variable "lifecycle_expiration_days" {
  type    = number
  default = 7
  validation {
    condition     = var.lifecycle_expiration_days >= 1 && var.lifecycle_expiration_days <= 365
    error_message = "lifecycle_expiration_days must be between 1 and 365."
  }
}

variable "ssm_parameters" {
  type    = map(string)
  default = {}
}

variable "log_groups" {
  description = "Map of log group name => retention in days."
  type        = map(number)
  default     = {}
  validation {
    condition     = alltrue([for days in values(var.log_groups) : days <= 30])
    error_message = "Log retention must be 30 days or less to keep cost low."
  }
}

variable "allowed_cidr_blocks" {
  type    = list(string)
  default = []
}
