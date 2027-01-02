variable "account_id" {
  description = "The 12-digit ID of your own lab account. Set it as TF_VAR_account_id. Never commit it."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be exactly 12 digits."
  }
}

variable "home_region" {
  description = "Region that holds the trail and its bucket."
  type        = string
  default     = "us-east-1"
}

variable "regions" {
  description = "Regions that get the per-region fixes. Scan the same list with Prowler."
  type        = set(string)
  default     = ["us-east-1"]

  validation {
    condition     = length(var.regions) > 0
    error_message = "Name at least one region."
  }
}

variable "log_retention_days" {
  description = "Days to keep trail logs. Short, because this is a lab."
  type        = number
  default     = 90

  validation {
    condition     = var.log_retention_days >= 1
    error_message = "log_retention_days must be 1 or more."
  }
}

# One switch per fix. Turn one off to break it on purpose, then scan again.
variable "controls" {
  description = "Which fixes are on."
  type = object({
    password_policy    = optional(bool, true)
    s3_block_public    = optional(bool, true)
    ebs_encryption     = optional(bool, true)
    imdsv2_default     = optional(bool, true)
    lock_default_sg    = optional(bool, true)
    access_analyzer    = optional(bool, true)
    cloudtrail         = optional(bool, true)
    ebs_snapshot_block = optional(bool, true)
  })
  default = {}
}
