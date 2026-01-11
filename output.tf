output "backup_vault_arn" {
  description = "作成されたバックアップボルトの一意識別子（ARN）。他のリソースからのアクセス制御や、クロスリージョンコピーの設定時に使用します。"
  value       = aws_backup_vault.main.arn
}

output "backup_plan_id" {
  description = "作成されたバックアッププランの識別ID。特定のバックアップジョブの状態確認や、CLI/APIを介した操作時に参照します。"
  value       = aws_backup_plan.main.id
}

output "iam_role_arn" {
  description = "AWS Backupサービスに割り当てられたIAMロールのARN。リソースのバックアップ・リストア権限を検証する際に参照します。"
  value       = aws_iam_role.backup_service_role.arn
}