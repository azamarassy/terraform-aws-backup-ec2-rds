# --------------------------------------------------------------------------------------------------
# Data Sources & Locals
# --------------------------------------------------------------------------------------------------
data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  common_tags = {
    Environment = "Production"
    Project     = "BackupSystem"
    ManagedBy   = "Terraform"
  }
}

# --------------------------------------------------------------------------------------------------
# AWS Backup Vault
# --------------------------------------------------------------------------------------------------
resource "aws_backup_vault" "main" {
  name          = var.backup_vault_name
  # force_destroyは開発環境等でVaultを強制削除したい場合にtrue、本番環境ではfalseを推奨
  force_destroy = var.delete_protection

  tags = merge(local.common_tags, { Name = var.backup_vault_name })
}

# --------------------------------------------------------------------------------------------------
# AWS Backup Plan
# --------------------------------------------------------------------------------------------------
resource "aws_backup_plan" "main" {
  name = var.backup_plan_name

  rule {
    rule_name         = var.rule_name
    target_vault_name = aws_backup_vault.main.name
    schedule          = var.schedule_expression
    
    # window設定：開始・完了までの猶予時間を分単位で指定
    start_window      = var.start_window_hours * 60
    completion_window = var.completion_window_days * 24 * 60

    lifecycle {
      cold_storage_after = var.cold_storage_transition_days # 低頻度アクセス層への移行日数
      delete_after       = var.delete_after_days            # 最終的な削除までの日数
    }
  }

  tags = merge(local.common_tags, { Name = var.backup_plan_name })
}

# --------------------------------------------------------------------------------------------------
# IAM Role for AWS Backup
# --------------------------------------------------------------------------------------------------
# AWS Backupサービスが各リソースの操作代行をするためのロール
resource "aws_iam_role" "backup_service_role" {
  name_prefix = "aws-backup-service-role-"
  description = "Role for AWS Backup to manage backups and restores"

  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
}

data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

# 特定のEC2ロールに対するPassRole権限（リストア時に必要）
resource "aws_iam_role_policy" "pass_role" {
  name = "allow-passrole-to-ec2-roles"
  role = aws_iam_role.backup_service_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = "iam:PassRole",
        Resource = [
          var.web_ec2_role_arn,
          var.app_ec2_role_arn
        ]
      }
    ]
  })
}

# AWS管理ポリシーの付与（バックアップ・リストアの標準権限）
resource "aws_iam_role_policy_attachment" "backup_standard_policies" {
  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup",
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
  ])

  role       = aws_iam_role.backup_service_role.name
  policy_arn = each.value
}

# --------------------------------------------------------------------------------------------------
# Backup Resource Selection (Targeting by Tags)
# --------------------------------------------------------------------------------------------------

resource "aws_backup_selection" "standard_selection" {
  iam_role_arn = aws_iam_role.backup_service_role.arn
  name         = "standard-resource-selection"
  plan_id      = aws_backup_plan.main.id

  # EC2 Web, App, RDS などのタグ条件を動的に追加
  # 変数側で list(object) 形式にしておくと、より柔軟に制御できます
  dynamic "selection_tag" {
    for_each = concat(var.ec2_web_tags, var.ec2_app_tags, var.rds_tags)
    content {
      type  = "STRINGEQUALS"
      key   = selection_tag.value.key
      value = selection_tag.value.value
    }
  }
}

# --------------------------------------------------------------------------------------------------
# Notifications
# --------------------------------------------------------------------------------------------------
resource "aws_backup_vault_notifications" "main" {
  backup_vault_name   = aws_backup_vault.main.name
  sns_topic_arn       = aws_sns_topic.backup_notifications.arn
  backup_vault_events = var.notification_events
}