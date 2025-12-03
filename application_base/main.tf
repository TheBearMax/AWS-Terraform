# Setup remote state
terraform {
  backend "s3" {
  }
}

# Setup AWS execution information
provider "aws" {
  region = var.region
}

# Get account information
data "aws_caller_identity" "current" {}

data "terraform_remote_state" "account_base" {
  backend = "s3"
  config = {
    bucket  = "terraform-remote-state-${data.aws_caller_identity.current.account_id}"
    key     = "account_base/terraform.tfstate"
    region  = "us-east-1"
    encrypt = "true"
  }
}

data "terraform_remote_state" "region_base" {
  backend = "s3"
  config = {
    bucket  = "terraform-remote-state-${data.aws_caller_identity.current.account_id}"
    key     = "region_base/${var.region}.tfstate"
    region  = "us-east-1"
    encrypt = "true"
  }
}

data "terraform_remote_state" "infrastructure_base" {
  backend = "s3"
  config = {
    bucket  = "terraform-remote-state-${data.aws_caller_identity.current.account_id}"
    key     = "infrastructure_base/${var.vpc_name}.tfstate"
    region  = "us-east-1"
    encrypt = "true"
  }
}

# Local variables
locals {
  tbm-log-bucket-name = "logging-${var.region}-${data.aws_caller_identity.current.account_id}"
  tbm-application     = "tbm"
  cost-pool                   = "AWS"
  business-capabilities       = "Reporting"
  finance_category            = "tbm"
  # role_max-tbm-ecs-instance_arn = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-instance_arn[0]
  # role_max-tbm-ecs-task-execution_arn = data.terraform_remote_state.account_base.outputs.role_max-tbm-ecs-task-execution_arn[0]

  common-tags = merge(
    var.base-tags,
    {
      "Application"           = local.tbm-application
      "Stage"                 = var.environment
      "Environment"           = var.environment
      "Cost Pool"             = local.cost-pool
      "Business Capabilities" = local.business-capabilities
      "Finance Category"      = local.finance_category
    },
  )
}
