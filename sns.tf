# --------------------------------------------------------------------------------------------------
# Data Sources & Locals
# --------------------------------------------------------------------------------------------------
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # リソース名のプレフィックスなどを一括管理。特定の名前がコード内に散らばるのを防ぎます
  name_prefix = "backup-notifications"
  
  common_tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# --------------------------------------------------------------------------------------------------
# AWS SNS Topic
# --------------------------------------------------------------------------------------------------
resource "aws_sns_topic" "backup_notifications" {
  # 変数やlocalsを組み合わせて名前を生成し、ハードコードを排除
  name = "${var.environment_name}-${local.name_prefix}-01"

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-${local.name_prefix}-01"
  })
}

# --------------------------------------------------------------------------------------------------
# SNS Topic Policy
# --------------------------------------------------------------------------------------------------
# AWS BackupサービスからこのSNSトピックへの通知（Publish）を許可する設定
resource "aws_sns_topic_policy" "backup_notifications_policy" {
  arn    = aws_sns_topic.backup_notifications.arn
  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

data "aws_iam_policy_document" "sns_topic_policy" {
  statement {
    sid    = "AllowAWSBackupToPublish"
    effect = "Allow"

    # AWS Backupサービスからのアクセスのみを許可
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }

    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.backup_notifications.arn]

    # セキュリティ向上のため、自アカウントからの要求であることを条件に追加
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

# --------------------------------------------------------------------------------------------------
# SNS Subscription
# --------------------------------------------------------------------------------------------------
# 指定したメールアドレスに通知を送信。適用後に手動での承認（Confirm）が必要です。
resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.backup_notifications.arn
  protocol  = "email"
  endpoint  = var.alarm_notification_email
}

# --------------------------------------------------------------------------------------------------
# Outputs
# --------------------------------------------------------------------------------------------------
output "sns_topic_arn" {
  description = "The ARN of the SNS topic for AWS Backup notifications"
  value       = aws_sns_topic.backup_notifications.arn
}