locals {
  tbm-sns-topic-name = "tbm-topic-${var.environment}"
}

resource "aws_sns_topic" "tbm-topic" {
  name              = local.tbm-sns-topic-name
  kms_master_key_id = "alias/aws/sns"
  # Tags
  tags = merge(
    local.common-tags,
    {
      "Name" = local.tbm-sns-topic-name
    },
  )
}

resource "aws_sns_topic_subscription" "tbm-topic-subscription" {
  topic_arn              = "arn:aws:sns:${var.region}:${data.aws_caller_identity.current.account_id}:tbm-topic-${var.environment}"
  protocol               = "https"
  endpoint               = var.pager_duty_subscription_endpoint
  endpoint_auto_confirms = "true"
}
