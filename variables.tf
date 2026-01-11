# --- 基本設定 ---
variable "environment_name" {
  description = "リソース名の接頭辞などに使用する環境識別子（例: prod, stg, dev）"
  type        = string
}

# --- AWS Backup 名前解決 ---
variable "backup_plan_name" {
  description = "AWS Backupプランの論理名"
  type        = string
}

variable "backup_vault_name" {
  description = "バックアップデータを保管するコンテナ（バックアップボルト）の名前"
  type        = string
}

variable "rule_name" {
  description = "バックアッププラン内で定義するスケジュールルールの識別名"
  type        = string
}

# --- スケジュール・期間設定 ---
variable "schedule_expression" {
  description = "バックアップ実行タイミングを定義するcron式。UTC基準で記述（例: cron(0 17 ? * SAT *) は日本時間の日曜AM02:00）"
  type        = string
  default     = "cron(0 17 ? * SAT *)"
}

variable "start_window_hours" {
  description = "予定時刻から何時間以内にバックアップを開始すべきかの猶予期間（時間単位）"
  type        = number
  default     = 8
}

variable "completion_window_days" {
  description = "バックアップ開始後、何日以内にジョブを完了させる必要があるかの期限（日単位）"
  type        = number
  default     = 7
}

# --- ライフサイクル設定 ---
variable "warm_storage_retention_days" {
  description = "通常のストレージ（ウォーム層）でデータを保持する期間（日単位）"
  type        = number
  default     = 14
}

variable "cold_storage_transition_days" {
  description = "作成からコールドストレージへ移行するまでの日数。0を指定するとコールド層への移行を行いません"
  type        = number
  default     = 0
}

variable "delete_after_days" {
  description = "バックアップ作成から最終的に削除されるまでの総保持期間（日単位）"
  type        = number
  default     = 14
}

# --- セキュリティ・保護 ---
variable "delete_protection" {
  description = "バックアップボルト自体の削除や、中身のデータの意図しない削除を防止する強制フラグ"
  type        = bool
  default     = true
}

# --- ターゲット指定（タグベース） ---
variable "ec2_web_tags" {
  description = "バックアップ対象として抽出するWeb層EC2インスタンスの識別タグ（キーと値のリスト）"
  type        = map(list(string))
  default = {
    "Role"        = ["Web"]
    "Environment" = ["Production"]
  }
}

variable "ec2_app_tags" {
  description = "バックアップ対象として抽出するApp層EC2インスタンスの識別タグ"
  type        = map(list(string))
  default = {
    "Role"        = ["App"]
    "Environment" = ["Production"]
  }
}

variable "rds_tags" {
  description = "バックアップ対象として抽出するRDSインスタンスの識別タグ"
  type        = map(list(string))
  default = {
    "Service"     = ["RDS"]
    "Environment" = ["Production"]
  }
}

# --- 通知設定 ---
variable "sns_topic_name" {
  description = "バックアップの成否通知を送信するためのSNSトピック名"
  type        = string
}

variable "notification_events" {
  description = "SNS通知のトリガーとなるイベントの種類（例: BACKUP_JOB_FAILED, RESTORE_JOB_COMPLETED など）"
  type        = list(string)
  default     = ["BACKUP_JOB_COMPLETED", "BACKUP_JOB_FAILED"]
}

variable "alarm_notification_email" {
  description = "バックアップ異常時などの通知を受け取るメールアドレス"
  type        = string
}

# --- 権限設定（IAM） ---
variable "web_ec2_role_arn" {
  description = "リストア時にWebサーバー用EC2に割り当てるIAMロールのARN"
  type        = string
}

variable "app_ec2_role_arn" {
  description = "リストア時にAppサーバー用EC2に割り当てるIAMロールのARN"
  type        = string
}