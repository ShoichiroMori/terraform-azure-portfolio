variable "github_oidc_subject" {
  description = "GitHub Actions OIDC subject for the deployment branch."
  type        = string
}

resource "azurerm_user_assigned_identity" "github_deploy" {
  name                = "${var.vnet_name}-github-deploy"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_federated_identity_credential" "github_deploy" {
  name                      = "github-main"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_deploy.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = var.github_oidc_subject
}

resource "azurerm_role_assignment" "github_deploy" {
  scope                            = azurerm_linux_web_app.app.id
  role_definition_name             = "Website Contributor"
  principal_id                     = azurerm_user_assigned_identity.github_deploy.principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

output "github_deploy_client_id" {
  value = azurerm_user_assigned_identity.github_deploy.client_id
}

output "github_deploy_tenant_id" {
  value = azurerm_user_assigned_identity.github_deploy.tenant_id
}
