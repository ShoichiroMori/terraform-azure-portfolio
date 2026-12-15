# Azure Terraform Portfolio

TerraformでAzureネットワーク基盤とLinux App Serviceを構築し、Pythonのサンプルアプリを公開するポートフォリオです。

## Architecture

```text
Azure: Japan East
└── portfolio-rg
    ├── portfolio-vnet (10.20.0.0/16)
    │   ├── snet-app (10.20.1.0/24)
    │   │   └── NSG: InternetからのSSH (TCP/22) を拒否
    │   ├── snet-private-endpoints (10.20.2.0/24)
    │   │   └── 将来利用予定。現在は未使用
    │   └── snet-appservice-integration (10.20.3.0/24)
    │       └── App Service用に委任、NSGを関連付け
    ├── Linux App Service Plan (B1)
    └── Linux Web App (Python 3.12)
```

App ServiceのVNet統合Subnetは、アプリからVNet内へ出ていく通信に使います。Web AppはHTTPSで公開しており、インターネットからの受信通信はSubnetのNSGでは制御されません。

## Resources

- Resource Group
- Virtual Networkと3つのSubnet
- Network Security GroupとSSH拒否ルール
- Linux App Service Plan (B1)
- Linux Web App
- System-assigned Managed Identity

## Application

- Python 3.12、Flask、Gunicorn
- `/`にポートフォリオページを表示
- `/health`でヘルス状態を返す

## Deploy infrastructure

前提条件: Terraform、Azure CLI、Azureサブスクリプション。Azure CLIでログインし、サブスクリプションIDを設定します。

```bash
cp -n terraform.tfvars.example terraform.tfvars
# terraform.tfvars の web_app_name を Azure 全体で一意な名前に変更
# github_oidc_subject は下記の GitHub Actions deployment を参照
az login
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init
terraform plan
terraform apply
```

## Deploy application

```bash
zip -j /tmp/portfolio-webapp.zip app.py requirements.txt
APP_NAME="$(awk -F '"' '/^web_app_name[[:space:]]*=/ { print $2; exit }' terraform.tfvars)"
az webapp deploy --resource-group portfolio-rg --name "$APP_NAME" --src-path /tmp/portfolio-webapp.zip --type zip
rm /tmp/portfolio-webapp.zip
```

アプリURLは次で確認できます。

```bash
terraform output -raw web_app_url
```

## GitHub Actions deployment

`main`への`app.py`、`requirements.txt`、デプロイワークフローの変更でWeb Appへデプロイします。手動実行も`main`ブランチで利用できます。

Azure側のユーザー割り当てマネージドIDにGitHubのOIDC資格情報を設定し、Web AppのスコープでWebsite Contributorを付与します。GitHubの`main`ブランチを信頼対象にしています。

初回の構築では、`terraform.tfvars`の`github_oidc_subject`を対象リポジトリの値に設定してください。次のコマンドで取得した接頭辞に`:ref:refs/heads/main`を追加します。

```bash
gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix
```

TerraformでIDとロールを作成した後、GitHub Actionsの設定を登録します。ロール割り当てを作成できるAzure権限が必要です。

```bash
terraform output -raw github_deploy_client_id | gh secret set AZURE_CLIENT_ID
terraform output -raw github_deploy_tenant_id | gh secret set AZURE_TENANT_ID
az account show --query id -o tsv | gh secret set AZURE_SUBSCRIPTION_ID
gh variable set AZURE_WEBAPP_NAME --body "YOUR_WEB_APP_NAME"
```

`YOUR_WEB_APP_NAME`には`terraform.tfvars`の`web_app_name`を指定します。ワークフローはGitHubが発行する短期のOIDCトークンでAzureにログインします。

## Security

- HTTPSを必須化
- WebDeployとFTPのBasic認証を無効化
- System-assigned Managed Identityを有効化
- Web Appは公開アクセス可能
- `terraform.tfvars`、Terraform state、`.terraform/`はGitHubに登録しない

## Cost

Linux App Service PlanのB1は、アプリへのアクセスがなくても稼働中は料金が発生します。不要なときは`terraform destroy`でTerraform管理対象を削除してください。

[Linux App Serviceの料金](https://azure.microsoft.com/ja-jp/pricing/details/app-service/linux/)

## Destroy

```bash
terraform destroy
```

実行前に表示される削除計画を確認してください。
