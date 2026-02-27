# Cloud-1 セットアップガイド

日本語によるCloud-1プロジェクトのセットアップガイドです。

## 前提条件

### ローカルマシン
- macOS または Linux
- Terraform >= 1.0
- Ansible >= 2.10
- AWS CLI v2
- jq (JSON処理)
- OpenSSL

macOSの場合:
```bash
brew install terraform ansible awscli jq openssl
```

### AWS アカウント
- アクティブなAWSアカウント
- IAM ユーザーまたはロール（EC2, VPC, IAM権限が必要）
- クレジットまたはサブスクリプション

### AWS認証情報の設定

```bash
# AWS CLI設定
aws configure

# または環境変数で設定
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_DEFAULT_REGION=ap-northeast-1
```

## インストール手順

### 1. リポジトリのクローン

```bash
git clone <repository-url>
cd cloud-1
```

### 2. 環境変数の設定

```bash
# .env ファイルを編集
cp .env.example .env
nano .env
```

アップデート内容:
- `MYSQL_ROOT_PASSWORD`: 16文字以上の強いパスワード
- `MYSQL_PASSWORD`: WordPress用データベースパスワード
- `WORDPRESS_ADMIN_PASSWORD`: WordPress管理者パスワード
- `WORDPRESS_ADMIN_EMAIL`: WordPress管理者メール
- `DOMAIN_NAME`: あなたのドメイン名（例: example.com）

パスワード生成例:
```bash
# ランダムなパスワード生成
openssl rand -base64 32
```

### 3. スクリプトに実行権限を付与

```bash
chmod +x scripts/deploy.sh
chmod +x scripts/backup.sh
chmod +x scripts/init.sh
```

### 4. SSL証明書の準備

自署証明書は自動生成されます。本番環境ではLet's Encryptを使用してください。

Let's Encrypt証明書の取得（オプション）:
```bash
# サーバー上で実行
sudo certbot certonly --standalone -d your-domain.com
```

## デプロイ実行

### ドレイラン（計画の確認）

```bash
# Terraform初期化
terraform init

# プラン確認
terraform plan
```

### 本番デプロイ

```bash
./scripts/deploy.sh
```

スクリプトの処理フロー:
1. 前提条件の確認
2. Terraform初期化
3. インフラ構成の計画
4. AWS上でリソース作成（確認後）
5. EC2インスタンスの起動
6. Ansibleインベントリの自動生成
7. Ansibleでサービス構成
8. Docker Composeでコンテナ起動

### デプロイ完了後

```bash
# EC2インスタンスのIPを確認
terraform output ec2_instance_ips

# WordPressへアクセス
https://your-domain.com

# PHPMyAdminへアクセス
https://your-domain.com/phpmyadmin/

# ログイン情報
- WordPress: .env の WORDPRESS_ADMIN_USER / WORDPRESS_ADMIN_PASSWORD
- PHPMyAdmin: root / .env の MYSQL_ROOT_PASSWORD
```

## トラブルシューティング

### Terraform エラー

**エラー**: "AWS credentials not found"
```bash
# 解決策
aws configure
# または
export AWS_ACCESS_KEY_ID=xxx
export AWS_SECRET_ACCESS_KEY=yyy
```

**エラー**: "No valid credential sources found"
```bash
# IAMロールの確認
aws sts get-caller-identity
```

### Ansible エラー

**エラー**: "Permission denied (publickey)"
```bash
# .pemファイルの権限確認
chmod 600 ~/.ssh/cloud1.pem

# インベントリーファイル確認
cat ansible/inventory.ini
```

**エラー**: "Failed to connect to the host via ssh"
```bash
# セキュリティグループの確認
# AWS Console -> VPC -> Security Groups -> Inbound Rules
# SSH (22) が許可されているか確認

# SSH接続テスト
ssh -i ~/.ssh/cloud1.pem ubuntu@<instance-ip>
```

### Docker コンテナ エラー

**MySQL起動失敗**:
```bash
# コンテナログ確認
docker-compose logs mysql

# マイグレーション実行
docker-compose exec mysql mysql_upgrade -u root -p

# 直接修復
docker-compose down
docker volume rm cloud1_mysql_data
docker-compose up -d mysql
```

**WordPress接続エラー**:
```bash
# コンテナ状態確認
docker-compose ps

# ログ確認
docker-compose logs wordpress

# MySQL接続テスト
docker-compose exec wordpress mysql -h mysql -u wpuser -p wordpress
```

**Nginxエラー 502 Bad Gateway**:
```bash
# Nginx設定確認
docker-compose exec nginx nginx -t

# ログ確認
docker-compose logs nginx

# Wordpressコンテナ状態確認
docker-compose exec wordpress php -v
```

### ネットワーク問題

**DNSが解決しない**:
```bash
# ドメインの確認
nslookup your-domain.com

# または
dig your-domain.com

# ルーターの設定を確認するか、テストIPでアクセス
curl -H "Host: your-domain.com" https://<instance-ip>
```

### パフォーマンス問題

**メモリ不足**:
```bash
# インスタンスタイプのアップグレード
# main.tf の instance_type を変更
# t3.micro -> t3.small

# メモリ使用状況確認
docker stats

# Swapを追加（緊急時）
sudo dd if=/dev/zero of=/swapfile bs=1G count=2
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

**CNF稼働**:
```bash
# CPU使用勤確認
docker stats

# 遅いクエリログ確認
docker-compose exec mysql tail -f /var/log/mysql/slow.log

# インデックス最適化
docker-compose exec mysql mysqlcheck -u root -p --optimize --all-databases
```

## バックアップと復元

### 定期バックアップの作成

```bash
# 手動バックアップ
./scripts/backup.sh /opt/cloud1

# cronジョブで毎日実行
0 2 * * * /path/to/scripts/backup.sh /opt/cloud1
```

### バックアップから復元

```bash
# MySQL復元
gunzip < backups/mysql_backup_*.sql.gz | docker-compose exec -T mysql mysql -u root -p wordpress

# ファイル復元
tar -xzf backups/wordpress_backup_*.tar.gz -C /opt/cloud1
```

## セキュリティチェックリスト

デプロイ後に確認すべき項目:

- [ ] .env ファイルの強いパスワード設定
- [ ] AWS セキュリティグループが正しく設定されている
- [ ] SSH鍵ファイルの権限が600に設定されている
- [ ] SSL/TLS証明書が有効になっている
- [ ] WordPress のセキュリティプラグインをインストール（Wor dfence等）
- [ ] 定期バックアップが動作している
- [ ] CloudTrailでAWSアクティビティを監視
- [ ] WAF（Web Application Firewall）の有効化
- [ ] 不要なポートが閉じられている

## コスト削減のヒント

AWS無料枠での利用:
1. `t3.micro` インスタンスタイプを使用（無料枠対象）
2. 使用していない時間にインスタンスを停止
3. 構成の定期見直し
4. CloudWatchアラーム設定

```bash
# インスタンス停止（再起動不要の場合）
terraform apply -target=aws_instance.cloud1 -var="instance_count=0"

# インスタンス再開
terraform apply -target=aws_instance.cloud1
```

## アップグレード手順

### WordPressプラグイン更新

```bash
# WordPress管理画面から行うか、コマンドラインで
docker-compose exec wordpress wp plugin update --all --allow-root
```

### Dockerイメージ更新

```bash
cd /opt/cloud1

# 新しいイメージ取得
docker-compose pull

# 新しいイメージで実行
docker-compose up -d
```

## プロジェクト削除

```bash
# 全リソース削除
terraform destroy

# 確認メッセージで "yes" を入力
```

## サポート情報

問題が発生した場合:
1. ログファイルを確認: `docker-compose logs`
2. AWS管理コンソールでリソース状態を確認
3. セキュリティグループの確認
4. EC2インスタンスのメタデータ確認

```bash
# インスタンスメタデータ確認
curl http://169.254.169.254/latest/meta-data/

# EC2接続テスト
ssh -vvv -i ~/.ssh/cloud1.pem ubuntu@<ip>
```

---

**注意**: このプロジェクトは実際のAWSリソースを使用します。請求が発生する可能性があります。定期的にAWSコンソールを確認し、不要なリソースは削除してください。
