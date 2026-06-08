resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_storage_account" "storage" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  allow_nested_items_to_be_public = false
}

resource "azurerm_application_insights" "ai" {
  name                = "${var.function_app_name}-ai"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
}

resource "azurerm_app_service_plan" "plan" {
  name                = "${var.function_app_name}-plan"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  sku {
    tier = "Dynamic"
    size = "Y1"
  }

  kind = "FunctionApp"
  reserved = true
}

locals {
  base_app_settings = {
    FUNCTIONS_WORKER_RUNTIME = "python"
    AzureWebJobsStorage = azurerm_storage_account.storage.primary_connection_string
    WEBSITE_RUN_FROM_PACKAGE = "1"
    APPINSIGHTS_INSTRUMENTATIONKEY = azurerm_application_insights.ai.instrumentation_key
  }

  keyvault_secret_appsetting = var.create_key_vault && length(var.redmine_api_key) > 0 ? {
    "REDMINE_API_KEY" = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.redmine[0].secret_uri_with_version})"
  } : {}

  function_app_app_settings = merge(local.base_app_settings, local.keyvault_secret_appsetting)
}

resource "azurerm_linux_function_app" "function" {
  name                       = var.function_app_name
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = azurerm_resource_group.rg.location
  service_plan_id            = azurerm_app_service_plan.plan.id
  storage_account_name       = azurerm_storage_account.storage.name
  storage_account_access_key = azurerm_storage_account.storage.primary_access_key

  identity {
    type = "SystemAssigned"
  }

  site_config {
    linux_fx_version = "Python|3.9"
  }

  app_settings = local.function_app_app_settings

  tags = var.tags
  depends_on = [azurerm_application_insights.ai]
}

# Optional Service Bus Namespace
resource "azurerm_servicebus_namespace" "sb" {
  count               = var.create_servicebus ? 1 : 0
  name                = var.servicebus_namespace_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Standard"
}

resource "azurerm_servicebus_namespace_authorization_rule" "sb_auth" {
  count               = var.create_servicebus ? 1 : 0
  name                = "RootManageSharedAccessKey"
  namespace_name      = azurerm_servicebus_namespace.sb[0].name
  resource_group_name = azurerm_resource_group.rg.name
  listen              = true
  send                = true
  manage              = true
  depends_on = [azurerm_servicebus_namespace.sb]
}

resource "azurerm_servicebus_queue" "queues" {
  count               = var.create_servicebus && length(var.queues) > 0 ? length(var.queues) : 0
  name                = var.queues[count.index]
  namespace_name      = azurerm_servicebus_namespace.sb[0].name
  resource_group_name = azurerm_resource_group.rg.name
}

# Optional Key Vault
resource "azurerm_key_vault" "kv" {
  count               = var.create_key_vault ? 1 : 0
  name                = var.key_vault_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  purge_protection_enabled = false
  soft_delete_enabled = true
}

# Create Key Vault secret from tfvars if provided
resource "azurerm_key_vault_secret" "redmine" {
  count = var.create_key_vault && length(var.redmine_api_key) > 0 ? 1 : 0
  name         = var.key_vault_secret_name
  value        = var.redmine_api_key
  key_vault_id = azurerm_key_vault.kv[0].id
  depends_on = [azurerm_key_vault.kv]
}

# Grant the Function App identity access to Key Vault secrets
resource "azurerm_key_vault_access_policy" "function_policy" {
  count               = var.create_key_vault ? 1 : 0
  key_vault_id        = azurerm_key_vault.kv[0].id
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = azurerm_linux_function_app.function.identity.principal_id

  secret_permissions = [
    "get",
    "list"
  ]

  depends_on = [azurerm_key_vault.kv, azurerm_linux_function_app.function]
}

# If ServiceBus created, add connection string as app setting
resource "azurerm_function_app_slot" "noop" {
  count = 0
  name = "noop"
}

# Outputs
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
