# =============================================================================
# Module: security
# =============================================================================
# Management account : delegates GuardDuty and Security Hub administration
# Security account   : runs the detectors, auto-enables member accounts, and
#                     alerts on high-severity findings
#
# Why delegate: detection that the management account (or a compromised
# workload account) can switch off is not detection. Findings from every
# member account aggregate in the Security account.
#
# Known limitation: Security Hub security-standard controls (CIS / FSBP) need
# AWS Config recording in each account. Config recorders are NOT deployed yet,
# so no standards are subscribed here. Security Hub acts as the findings
# aggregator (GuardDuty -> Security Hub).
# =============================================================================

# -----------------------------------------------------------------------------
# GuardDuty
# -----------------------------------------------------------------------------

resource "aws_guardduty_organization_admin_account" "this" {
  provider = aws.management

  admin_account_id = var.security_account_id
}

resource "aws_guardduty_detector" "security" {
  provider = aws.security

  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
}

resource "aws_guardduty_organization_configuration" "this" {
  provider = aws.security

  detector_id                      = aws_guardduty_detector.security.id
  auto_enable_organization_members = "ALL"

  depends_on = [aws_guardduty_organization_admin_account.this]
}

# -----------------------------------------------------------------------------
# Security Hub
# -----------------------------------------------------------------------------

resource "aws_securityhub_account" "management" {
  provider = aws.management

  enable_default_standards = false
}

resource "aws_securityhub_organization_admin_account" "this" {
  provider = aws.management

  admin_account_id = var.security_account_id

  depends_on = [aws_securityhub_account.management]
}

resource "aws_securityhub_account" "security" {
  provider = aws.security

  enable_default_standards = false
}

resource "aws_securityhub_organization_configuration" "this" {
  provider = aws.security

  auto_enable           = true
  auto_enable_standards = "NONE"

  depends_on = [
    aws_securityhub_organization_admin_account.this,
    aws_securityhub_account.security,
  ]
}

# -----------------------------------------------------------------------------
# Alerting: GuardDuty finding with severity >= 7 -> EventBridge -> SNS -> e-mail
# -----------------------------------------------------------------------------

resource "aws_sns_topic" "alerts" {
  provider = aws.security

  name = "${var.name_prefix}-guardduty-alerts"
}

resource "aws_sns_topic_policy" "alerts" {
  provider = aws.security

  arn = aws_sns_topic.alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowEventBridgePublish"
        Effect    = "Allow"
        Principal = { Service = "events.amazonaws.com" }
        Action    = "sns:Publish"
        Resource  = aws_sns_topic.alerts.arn
      }
    ]
  })
}

resource "aws_cloudwatch_event_rule" "guardduty_high" {
  provider = aws.security

  name        = "${var.name_prefix}-guardduty-high-severity"
  description = "GuardDuty findings with severity 7 or higher"

  event_pattern = jsonencode({
    source        = ["aws.guardduty"]
    "detail-type" = ["GuardDuty Finding"]
    detail = {
      severity = [{ numeric = [">=", 7] }]
    }
  })
}

resource "aws_cloudwatch_event_target" "guardduty_to_sns" {
  provider = aws.security

  rule = aws_cloudwatch_event_rule.guardduty_high.name
  arn  = aws_sns_topic.alerts.arn
}

resource "aws_sns_topic_subscription" "email" {
  count    = var.alert_email == "" ? 0 : 1
  provider = aws.security

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
  tags = {
    Purpose = "guardduty-alerting"
  }
}
