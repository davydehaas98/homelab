# Tells by email when the home goes quiet: Alertmanager publishes its always-firing Watchdog alert to a topic
# (kubernetes/monitoring/prometheus), and an alarm fires when nothing arrives.
resource "aws_sns_topic" "heartbeat" {
  name = "homelab-heartbeat"
}

resource "aws_sns_topic" "alerts" {
  name = "homelab-alerts"
}

# The address confirms once, by the link in the first mail
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_metric_alarm" "heartbeat" {
  alarm_name        = "homelab-heartbeat"
  alarm_description = "Nothing from Alertmanager for 30 minutes: the home, its internet or its monitoring is down"

  namespace   = "AWS/SNS"
  metric_name = "NumberOfMessagesPublished"
  dimensions = {
    TopicName = aws_sns_topic.heartbeat.name
  }

  statistic           = "Sum"
  period              = 900
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}
