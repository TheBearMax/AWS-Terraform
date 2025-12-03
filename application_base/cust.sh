#!/usr/bin/env bash

TF_ACTION=${1:-"plan"}

ENVIRONMENT=cust

terraform init -reconfigure -upgrade=true -input=false -backend=true -backend-config=../backends/${ENVIRONMENT}.tfvars
terraform ${TF_ACTION} -var-file=../tfvars/${ENVIRONMENT}.tfvars
