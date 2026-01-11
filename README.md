# AWS Backup Infrastructure with Terraform

学習用に構築した環境をバックアップするためのTerraformコードです。  
EC2（Web/App層）およびRDSインスタンスを対象とした、タグベースの自動バックアップおよび通知システムです。

## 主な機能

* **自動バックアップ**: タグ（`Role`, `Service`, `Environment`）に基づいて対象リソースを自動検出し、バックアップを実行。
* **ライフサイクル管理**: ウォームストレージからコールドストレージへの自動移行、および保持期間を過ぎたデータの自動削除。
* **通知システム**: バックアップの完了または失敗時に、SNS経由で指定したメールアドレスへ通知。
* **削除保護**: 本番環境での誤操作によるバックアップボルトの削除を防止（`delete_protection`）。
* **IAM最小権限**: AWS Backup専用のIAMロールを作成し、リストア時に必要な`PassRole`権限も適切に設定。

1. **AWS Backup Vault**: バックアップデータの安全な保管場所。
2. **AWS Backup Plan**: スケジュール（cron）と保持ポリシーを定義。
3. **SNS Topic**: 通知ハブ。メール購読により管理者に通知を送信。
4. **IAM Role**: AWS管理ポリシーと特定のリストア権限を付与。

下記環境で使用しており、EC2, RDSのバックアップを作成できます。
![構成図](EC2-architecture構成図.jpg)

## 使い方

### 1. リポジトリのクローン

```bash
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name
```

### 2. 変数の設定

`terraform.tfvars` ファイルを新規作成し、お使いの環境に合わせて値を設定してください。
**※このファイルは絶対にGitHubにプッシュしないでください。**

```hcl
environment_name         = "prod"
backup_vault_name        = "prod-main-vault"
backup_plan_name         = "prod-daily-backup-plan"
rule_name                = "DailyBackup"
alarm_notification_email = "admin@example.com"
web_ec2_role_arn         = "arn:aws:iam::123456789012:role/web-server-role"
app_ec2_role_arn         = "arn:aws:iam::123456789012:role/app-server-role"
```

### 3. デプロイ

```bash
terraform init
terraform plan
terraform apply
```