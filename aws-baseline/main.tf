data "aws_partition" "current" {}

locals {
  account = var.account_id
  on      = var.controls
}

# ---------------------------------------------------------------- account-wide

resource "aws_iam_account_password_policy" "this" {
  count = local.on.password_policy ? 1 : 0

  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  password_reuse_prevention      = 24
  allow_users_to_change_password = true
}

resource "aws_s3_account_public_access_block" "this" {
  count = local.on.s3_block_public ? 1 : 0

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ------------------------------------------------------------------ per region

resource "aws_ebs_encryption_by_default" "this" {
  for_each = local.on.ebs_encryption ? var.regions : toset([])

  region  = each.key
  enabled = true
}

resource "aws_ebs_snapshot_block_public_access" "this" {
  for_each = local.on.ebs_snapshot_block ? var.regions : toset([])

  region = each.key
  state  = "block-all-sharing"
}

# New virtual machines must use IMDSv2, which blunts credential theft through SSRF.
resource "aws_ec2_instance_metadata_defaults" "this" {
  for_each = local.on.imdsv2_default ? var.regions : toset([])

  region                      = each.key
  http_tokens                 = "required"
  http_put_response_hop_limit = 1
}

data "aws_vpc" "default" {
  for_each = local.on.lock_default_sg ? var.regions : toset([])

  region  = each.key
  default = true
}

# Listing no rules removes every rule. Turning this off does NOT put the old rules back.
resource "aws_default_security_group" "this" {
  for_each = local.on.lock_default_sg ? var.regions : toset([])

  region = each.key
  vpc_id = data.aws_vpc.default[each.key].id
}

# Type ACCOUNT looks for access from outside the account. The unused-access and
# internal-access types cost money, so they are not used here.
resource "aws_accessanalyzer_analyzer" "this" {
  for_each = local.on.access_analyzer ? var.regions : toset([])

  region        = each.key
  analyzer_name = "lab-external-access"
  type          = "ACCOUNT"
}
