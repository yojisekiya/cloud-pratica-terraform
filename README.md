# cloud-pratica-terraform

Cloud Pratica の AWS インフラ(Slack Metrics アプリケーション基盤)を Terraform で管理するリポジトリです。
コンソールで作成済みのリソースを `import` で取り込み、用途ごとのモジュールに整理しています。

## ディレクトリ構成

```
.
├── .terraform-version      # 使用する Terraform のバージョン(tfenv 用)
├── stg/                    # stg 環境のルートモジュール
│   ├── aws.tf              # 各モジュールの呼び出し
│   ├── backend.tf          # tfstate の保存先(S3)
│   ├── variables.tf        # 環境固有の値(locals)
│   └── versions.tf         # Terraform / provider のバージョン、provider 設定
└── modules/
    └── aws/
        └── <module>/       # main.tf / variables.tf / outputs.tf
```

- `stg/` が実際に `plan` / `apply` を実行するディレクトリです。
- `modules/aws/` 配下は AWS サービス単位のモジュールです。
- `*_unit` モジュール(`acm_unit` / `ecr_unit` / `route53_unit`)は 1 単位分のリソースを作る再利用用モジュールで、複数回呼び出して使います(例: ACM 証明書を `ap-northeast-1` と `us-east-1` で 1 つずつ作成)。

## 前提条件

| ツール | バージョン / 設定 |
| --- | --- |
| Terraform | `1.14.1`(`.terraform-version`。`required_version = "~> 1.14.1"`) |
| AWS provider | `~> 6.34.0` |
| AWS CLI プロファイル | `cp-terraform-stg`(リージョン `ap-northeast-1`) |

tfenv を使う場合は、リポジトリ直下で `tfenv install` を実行すると `.terraform-version` のバージョンが入ります。
環境変数は direnv の `.envrc` で管理する想定で、`.envrc` は Git の管理対象外です。

## State 管理

tfstate は S3 backend で管理しています。

| 項目 | 値 |
| --- | --- |
| bucket | `cp-terraform-yoji-stg` |
| key | `main.tfstate` |
| region | `ap-northeast-1` |

## 使い方

```sh
cd stg
terraform init
terraform fmt -recursive ..
terraform validate
terraform plan
terraform apply
```

`apply` の前に必ず `plan` の差分を確認してください。

## 管理しているリソース

| 分類 | モジュール | 主なリソース |
| --- | --- | --- |
| ネットワーク | `vpc` | VPC |
| | `subnet` | public / private サブネット(1a, 1c) |
| | `internet_gateway` | Internet Gateway |
| | `route_table` | public / private ルートテーブルと関連付け |
| | `security_group` | ALB / bastion / DB / NAT / backend などのセキュリティグループ |
| | `ec2` | bastion、NAT インスタンス |
| コンテナ | `ecr` / `ecr_unit` | ECR リポジトリとライフサイクルポリシー |
| | `ecs` | ECS クラスター、slack-metrics-api サービス、オートスケーリング |
| | `ecs_task_definition` | slack-metrics-api / batch、db-migrator のタスク定義 |
| | `target_group` | ALB ターゲットグループ |
| | `alb` | ALB、HTTPS リスナー、リスナールール |
| データ | `rds` | RDS インスタンス、パラメータグループ、サブネットグループ |
| | `secrets_manager` | DB 用シークレット |
| | `s3` | 設定ファイル用バケット、Slack Metrics 用バケット |
| | `sqs` | Slack Metrics 用キューと DLQ |
| 配信 / DNS / 証明書 | `cloudfront` | CloudFront ディストリビューション、OAC |
| | `route53_unit` | ホストゾーン、レコード、SES 用 DNS レコード |
| | `acm_unit` | ACM 証明書 |
| メール | `ses` | SES メールアイデンティティ、MAIL FROM 設定 |
| 権限 | `iam_role` | IAM ロール、IAM ポリシー |
| スケジューラ | `event_bridge_scheduler` | RDS / EC2 の停止・起動、ECS のスケールイン(コスト削減)、Slack ワークスペースの同期 |

## リソースを追加するとき

1. `modules/aws/<module>/` に `main.tf` / `variables.tf` / `outputs.tf` を作ります。
2. `stg/aws.tf` に `module "aws_<module>"` ブロックを追加します。
3. 環境ごとに変わる値は `stg/variables.tf` の `locals` に定義し、モジュールの引数として渡します。
4. 既存のリソースを取り込む場合は `import` ブロックで state に取り込んでから、モジュールに移します。

## 開発の流れ

1. `main` から `feat/...` や `chore/...` のブランチを作ります。
2. 変更をコミットし、`terraform plan` の結果を確認してから Pull Request を作ります。
3. レビュー後に `main` へマージし、`apply` します。
