# Azure Terraform Portfolio

Azureのネットワーク基盤をTerraformで構築するポートフォリオです。
現在はResource Group、Virtual Network、Subnet、Network Security Groupを管理しています。

## Architecture

```text
Azure: Japan East
└── portfolio-rg
    ├── portfolio-vnet        10.20.0.0/16
    │   ├── snet-app           10.20.1.0/24
    │   │   └── portfolio-vnet-app-nsg
    │   │       └── InternetからのSSH (TCP/22) を拒否
    │   └── snet-private-endpoints  10.20.2.0/24
    │       └── 将来のPrivate Endpoint用。現在は未使用
    └── AzureリソースはTerraformで管理
```

## Resources

- Resource Group
- Virtual Network
- App Subnet
- Private Endpoint用Subnet（現在は未使用）
- Network Security Group
- SSH拒否ルール
- SubnetとNSGの関連付け

## Usage

```bash
terraform init
cp terraform.tfvars.example terraform.tfvars
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform plan
terraform apply
```

## Destroy

不要になったAzureリソースを削除するには、次を実行します。

```bash
terraform destroy
```

## Cost

現在はネットワーク基盤のみです。VMやPublic IPなどのワークロードは作成していません。将来リソースを追加すると、料金が発生することがあります。

## Security

- Azureへの認証にはローカルのAzure CLIを使います。
- サブスクリプションIDはTerraformコードに直接書きません。
- `terraform.tfvars`とTerraformのstateファイルはGitHubに公開しません。