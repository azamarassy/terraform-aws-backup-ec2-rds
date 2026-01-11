下記環境のバックアップのパラメーターです。
![構成図](EC2-architecture構成図.jpg)


## 1. バックアップルール (Backup Rule)

具体的な実行スケジュールやウィンドウの設定です。

| 項目 | 設定値 | 根拠・説明 |
| --- | --- | --- |
| **ルール名** | `weekly-backup-rule` | 公式：「1-50文字、大文字小文字区別、英数字・ハイフン使用可」に準拠 |
| **バックアップ頻度** | `Weekly` | 公式：「毎時・12時間・日次・週次・月次から選択可能」、要件の週1回に対応 |
| **スケジュール式** | `cron(0 2 ? * SUN *)` | 公式のcron式例に準拠。日曜日午前2時実行で業務影響を最小化 |
| **開始時間** | `02:00 JST` | 深夜帯実行により日中の作業への影響を回避 |
| **開始ウィンドウ** | `8時間` | 公式デフォルト値 |
| **完了ウィンドウ** | `7日` | 公式デフォルト値 |

**【参照ドキュメント】**

* [Plan options and configuration](https://docs.aws.amazon.com/aws-backup/latest/devguide/plan-options-and-configuration.html)
* [Creating a backup plan](https://docs.aws.amazon.com/aws-backup/latest/devguide/creating-a-backup-plan.html)

---

## 2. ライフサイクル設定 (Lifecycle)

データの保持期間とストレージ層の管理です。

| 項目 | 設定値 | 根拠・説明 |
| --- | --- | --- |
| **ウォームストレージ保持期間** | `14日` | 公式：「1日-100年の範囲」。学習用環境のため、コスト削減のため短めに設定 |
| **コールドストレージ移行** | `無効` | 公式：「90日以上の保持期間が必要」。14日保持のため対象外 |
| **総保持期間** | `14日` | 公式：「DeleteAfterDaysパラメータで設定」。学習用短期設定 |
| **削除保護** | `無効` | 学習環境での操作性を重視し、誤削除防止機能は無効化 |

**【参照ドキュメント】**

* [Plan options and configuration](https://docs.aws.amazon.com/aws-backup/latest/devguide/plan-options-and-configuration.html)

---

## 3. リソース割り当て (Resource Assignment)

バックアップ対象となるリソースの指定方法です。

| 対象リソース | 選択方法 | 根拠・説明 |
| --- | --- | --- |
| **EC2インスタンス（Web）** | タグベース | 公式：「タグ統合により一貫した方法でバックアップ適用可能」 |
| **EC2インスタンス（App）** | タグベース | 同上 |
| **RDS** | タグベース | 同上 |

**【参照ドキュメント】**

* [Assigning resources](https://docs.aws.amazon.com/aws-backup/latest/devguide/assigning-resources.html)

---

## 4. IAMロール設定 (IAM Role)

実行に必要な権限の設定です。

| 項目 | 設定値 | 根拠・説明 |
| --- | --- | --- |
| **サービスロール** | `AWSBackupDefaultServiceRole` | 公式：「デフォルトサービスロール、コンソール初回使用時に自動作成」 |
| **管理ポリシー** | `AWSBackupServiceRolePolicyForBackup`<br>

<br>`AWSBackupServiceRolePolicyForRestores` | 公式：「デフォルトロールに含まれる2つの管理ポリシー」 |
| **追加権限** | `不要` | 公式：「デフォルトロールで全サービスのバックアップ・リストア権限を包含」 |

**【参照ドキュメント】**

* [IAM service-linked roles for AWS Backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/iam-service-roles.html)

---

## 5. 監視・通知設定 (Monitoring & Notification)

ジョブ実行状況の可視化設定です。

| 項目 | 設定値 | 根拠・説明 |
| --- | --- | --- |
| **CloudWatch監視** | `有効` | AWS標準的な監視手法、バックアップジョブの成功・失敗を追跡 |
| **SNS通知** | `有効` | 学習用にSNSを設定 |
| **通知対象** | `バックアップ失敗、完了` | 成功・失敗両方を通知 |

---

## 6. セキュリティ・その他設定

暗号化やマルチアカウント/リージョン対応です。

| 項目 | 設定値 | 根拠・説明 |
| --- | --- | --- |
| **暗号化** | `AWS管理キー` | 学習用として管理を簡素化 |
| **クロスリージョンコピー** | `無効` | 学習用なのでコスト削減のため無効 |
| **クロスアカウントアクセス** | `無効` | 単一アカウントでの利用のため不要 |

**【参照ドキュメント】**

* [IAM service-linked roles for AWS Backup](https://docs.aws.amazon.com/aws-backup/latest/devguide/iam-service-roles.html)
* [Creating a backup plan](https://docs.aws.amazon.com/aws-backup/latest/devguide/creating-a-backup-plan.html)

