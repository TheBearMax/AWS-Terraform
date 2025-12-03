resource "aws_cloudwatch_metric_alarm" "ecs_low_cpu" {
  alarm_name          = "tbm-${var.environment}-ecs-low-cpu"
  namespace           = "AWS/ECS"
  alarm_description   = "This metric monitors ECS Instance cpu utilization"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "CPUUtilization"
  statistic           = "SampleCount"
  threshold           = "1"
  period              = "60"

  dimensions = {
    ClusterName = aws_ecs_cluster.tbm-ecs-cluster.name
    ServiceName = aws_ecs_service.tbm-ecs-service.name
  }

  alarm_actions = [aws_sns_topic.tbm-topic.arn]
}
