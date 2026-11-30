output "guardduty_detector_id" {
  description = "GuardDuty detector ID in the Security account"
  value       = aws_guardduty_detector.security.id
}

output "alerts_topic_arn" {
  description = "SNS topic ARN for high-severity findings"
  value       = aws_sns_topic.alerts.arn
}
