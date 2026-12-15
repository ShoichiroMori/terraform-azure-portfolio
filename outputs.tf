output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "app_subnet_id" {
  value = azurerm_subnet.app.id
}

output "private_endpoint_subnet_id" {
  value = azurerm_subnet.private_endpoints.id
}

output "app_nsg_id" {
  value = azurerm_network_security_group.app.id
}
output "web_app_url" {
  value = "https://${azurerm_linux_web_app.app.default_hostname}"
}
