output "function_app_name" {
  value = azurerm_linux_function_app.function.name
}

output "function_app_principal_id" {
  value = azurerm_linux_function_app.function.identity.principal_id
}

output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "app_insights_instrumentation_key" {
  value = azurerm_application_insights.ai.instrumentation_key
}

output "servicebus_connection_string" {
  value = var.create_servicebus ? azurerm_servicebus_namespace_authorization_rule.sb_auth[0].primary_connection_string : ""
}

output "key_vault_uri" {
  value = var.create_key_vault ? azurerm_key_vault.kv[0].vault_uri : ""
}
