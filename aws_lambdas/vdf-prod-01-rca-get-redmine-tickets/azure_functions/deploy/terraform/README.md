Terraform to provision Azure infra for vdf-rca-get-redmine-tickets

Usage:
1. Install Terraform 1.x
2. Copy terraform.tfvars.example -> terraform.tfvars and edit values
3. az login (or configure Service Principal)
4. terraform init
5. terraform plan
6. terraform apply

Notes:
- The Function App uses a SystemAssigned identity and the Key Vault access policy is created to allow that identity to get secrets.
- If create_servicebus = true but queues list is empty, the namespace will be created but no queues.
- After apply: set REDMINE_API_KEY as a secret in Key Vault and reference it from Function App app settings or fetch it with Managed Identity at runtime.
