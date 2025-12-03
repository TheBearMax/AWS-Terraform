locals {
  tbm-ecr-repo-name = "tbm-ecr-repo-${var.environment}"
}

resource "aws_ecr_repository" "tbm" {
  name = local.tbm-ecr-repo-name

  # Tags
  tags = merge(
    local.common-tags,
    {
      "Name" = local.tbm-ecr-repo-name
    }
  )
}

resource "aws_ecr_repository" "tbm_auth" {
  name                 = "tbm-ecr-auth-repo-${var.environment}"
  image_tag_mutability = "MUTABLE"
  tags = merge(
    local.common-tags,
    {
      "Name" = local.tbm-ecr-repo-name
    }
  )
}

resource "aws_ecr_repository" "tbm_proxy" {
  name                 = "tbm-ecr-proxy-repo-${var.environment}"
  image_tag_mutability = "MUTABLE"
  tags = merge(
    local.common-tags,
    {
      "Name" = local.tbm-ecr-repo-name
    }
  )
}
