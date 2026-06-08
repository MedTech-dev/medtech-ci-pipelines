variable "location" {
  type    = string
  default = "westeurope"
}

variable "resource_group_name" {
  type    = string
  default = "rg-vdf-rca"
}

variable "function_app_name" {
  type    = string
  default = "vdf-rca-get-redmine-tickets-func"
}

variable "storage_account_name" {
  type    = string
  default = "vdfrcagetrdmnsa"
}

variable "create_servicebus" {
  type    = bool
  default = true
}

variable "servicebus_namespace_name" {
  type    = string
  default = "vdf-rca-sb"
}

variable "queues" {
  type    = list(string)
  default = []
}

variable "create_key_vault" {
  type    = bool
  default = true
}

variable "key_vault_name" {
  type    = string
  default = "vdf-rca-kv"
}

variable "function_app_region" {
  type    = string
  default = "westeurope"
}

variable "tags" {
  type = map(string)
  default = {
    Environment = "prod-01"
    Project     = "RCAs"
  }
}

# Sensitive secret value for REDMINE API key. Provide in terraform.tfvars (terraform.tfvars should NOT be committed).
variable "redmine_api_key" {
  type      = string
  default   = ""
  sensitive = true
}

variable "key_vault_secret_name" {
  type    = string
  default = "REDMINE_API_KEY"
}
