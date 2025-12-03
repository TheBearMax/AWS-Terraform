# =========================================================================================================================
#   Command Line Variables
# =========================================================================================================================

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "terraform_remote_state" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type = string
  #default = "poc"
}

# =========================================================================================================================
#   Stage Variables
# =========================================================================================================================

variable "anv" {
  type = string
}

# =========================================================================================================================
#   Remote State Variables
# =========================================================================================================================

variable "base-tags" {
  type    = map(string)
  default = {}
}

//variable "tbm-project-id" {
//  type = "string"
//}

//variable "tbm-project-name" {
//  type = "string"
//}
//

# variable "vpc_name" {
#   type = string
# }

# variable "tbm-vpc-id" {
#   type = string
# }

# variable "tbm-vpc-endpoint-dns" {
#   type = string
# }

# variable "tbm-vpc-endpoint" {
#   type = string
# }

# variable "tbm-vpc-subnet-1" {
#   type = string
# }

# variable "tbm-vpc-subnet-2" {
#   type = string
# }

# variable "tbm-public-subnet-az1-id" {
#   type = string
# }

# variable "tbm-public-subnet-az2-id" {
#   type = string
# }

# variable "layer-tbm-shared-version" {
#   type    = string
#   default = "Not Supplied"
# }

# variable "tbm-vpc-security-group-https" {
#   type = string
# }

# variable "tbm-security-group-ingress-internal-http" {
#   type = string
# }

# variable "tbm-security-group-ingress-internal-https" {
#   type = string
# }

# variable "tbm-security-group-ingress-external-http" {
#   type = string
# }

# variable "tbm-security-group-ingress-external-https" {
#   type = string
# }

# variable "tbm-security-group-egress-external-http" {
#   type = string
# }

# variable "tbm-security-group-egress-external-https" {
#   type = string
# }

# variable "tbm-security-group-egress-internal-http" {
#   type = string
# }

# variable "tbm-vpc-security-group-postgres" {
#   type = string
# }

# variable "tbm-security-group-egress-internal-postgres" {
#   type = string
# }

# variable "max-tbm-ecs-instance-role" {
#   type = string
# }

# variable "max-tbm-ecs-task-execution-role" {
#   type = string
# }

# variable "tbm-subnets-private-az1-id" {
#   type = string
# }

# variable "tbm-subnets-private-az2-id" {
#   type = string
# }

# variable "tbm-api-custom-security-group" {
#   type = string
# }

variable "aws_domain_name" {
  type    = string
  default = "*.max-sdlc.cloud"
}

variable "tbm_base_domain_name" {
  type    = string
  default = "max-sdlc.cloud."
}

# variable "postgres_host" {
#   type = string
# }

# variable "postgres_user" {
#   type = string
# }

# variable "postgres_password" {
#   type = string
# }

# variable "postgres_database" {
#   type = string
# }

variable "subdomain_prefix" {
  default = "string"
}

variable "baseUrl" {
  type = string
}

variable "redirectUrl" {
  type = string
}

variable "pager_duty_subscription_endpoint" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "certificate_arn" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "secure_auth_url" {
  type        = string
  description = "RGA SSO login url"
}

variable "valid_redirect_domains" {
  type = string
}

variable "proxy_timeout" {
  type        = number
  default     = 600000
  description = "timeout is in ms default to 10 mins"
}
