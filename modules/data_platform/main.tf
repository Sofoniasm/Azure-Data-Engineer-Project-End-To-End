terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.39.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7.0"
    }
  }
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  lower   = true
  numeric = true
  special = false
}

resource "azurerm_resource_group" "rg" {
  name     = "${var.project_name}-rg"
  location = var.location
  tags     = var.tags
}

# Storage Account (ADLS Gen2)
resource "azurerm_storage_account" "datalake" {
  name                     = "st${random_string.suffix.result}dl"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  is_hns_enabled           = true
  allow_nested_items_to_be_public = false
  tags = var.tags
}

# ADLS Gen2 Filesystems (required for Synapse linkage)
resource "azurerm_storage_data_lake_gen2_filesystem" "raw" {
  name               = "raw"
  storage_account_id = azurerm_storage_account.datalake.id
}

resource "azurerm_storage_data_lake_gen2_filesystem" "curated" {
  name               = "curated"
  storage_account_id = azurerm_storage_account.datalake.id
}

# Key Vault (dev-friendly defaults)
resource "azurerm_key_vault" "kv" {
  name                        = "kv${random_string.suffix.result}"
  location                    = var.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = false
  public_network_access_enabled = true
  tags = var.tags
}

# Key Vault access for current user (dev convenience)
resource "azurerm_key_vault_access_policy" "kv_ap_user" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = ["Get", "List", "Set", "Delete"]
}

# Optional: subscription budget
resource "azurerm_consumption_budget_subscription" "dev_budget" {
  count        = var.enable_budget ? 1 : 0
  name         = "${var.project_name}-dev-budget"
  amount       = var.budget_amount
  time_grain   = "Monthly"
  subscription_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"

  time_period {
  start_date = formatdate("YYYY-MM-01T00:00:00Z", timestamp())
    end_date   = "2030-12-31T00:00:00Z"
  }

  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Actual"
    contact_emails = ["you@example.com"]
  }
}

data "azurerm_client_config" "current" {}

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.project_name}-law"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = var.log_analytics_sku
  retention_in_days   = 30
  tags                = var.tags
}

# Data Factory with Managed Identity
resource "azurerm_data_factory" "adf" {
  name                = "${var.project_name}-adf-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# Diagnostics: ADF -> Log Analytics
resource "azurerm_monitor_diagnostic_setting" "adf_diagnostics" {
  name                       = "${var.project_name}-adf-diag"
  target_resource_id         = azurerm_data_factory.adf.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  dynamic "enabled_log" {
    for_each = toset(["ActivityRuns", "PipelineRuns", "TriggerRuns"])
    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# RBAC: Allow ADF MI to access ADLS Gen2 (Blob Data Contributor)
resource "azurerm_role_assignment" "adf_to_storage_blob_contrib" {
  scope                = azurerm_storage_account.datalake.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_data_factory.adf.identity[0].principal_id
}

# Key Vault access policy for ADF MI (dev only)
resource "azurerm_key_vault_access_policy" "kv_ap_adf" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_data_factory.adf.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# Optional: Event Hubs (Basic)
resource "azurerm_eventhub_namespace" "ehns" {
  count               = var.create_eventhub ? 1 : 0
  name                = "ehns-${var.project_name}-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Basic"
  capacity            = 1
  tags                = var.tags
}

resource "azurerm_eventhub" "events" {
  count               = var.create_eventhub ? 1 : 0
  name                = "events"
  namespace_id        = azurerm_eventhub_namespace.ehns[0].id
  partition_count     = 1
  message_retention   = 1
}

// ADF sample pipeline omitted for azurerm v4 compatibility; add via separate module later

# Optional: Azure Databricks Workspace (dev minimal)
resource "azurerm_databricks_workspace" "dbw" {
  count               = var.create_databricks ? 1 : 0
  name                = "dbw-${var.project_name}-${random_string.suffix.result}"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = var.databricks_sku
  tags                = var.tags
}

# Optional: Synapse Workspace (serverless orientation for dev)
resource "azurerm_synapse_workspace" "syn" {
  count                               = var.create_synapse ? 1 : 0
  name                                = "syn-${var.project_name}-${random_string.suffix.result}"
  resource_group_name                  = azurerm_resource_group.rg.name
  location                            = coalesce(var.synapse_location, var.location)
  storage_data_lake_gen2_filesystem_id = azurerm_storage_data_lake_gen2_filesystem.raw.id
  sql_administrator_login             = var.synapse_sql_admin_login
  sql_administrator_login_password    = random_password.syn_sql_admin.result

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

resource "random_password" "syn_sql_admin" {
  length           = 16
  special          = true
  override_special  = "!@#$%^&*()-_=+[]{}"
}

# RBAC: Allow Synapse MSI to access ADLS (Reader is enough for external tables; adjust as needed)
resource "azurerm_role_assignment" "syn_to_storage_reader" {
  count               = var.create_synapse ? 1 : 0
  scope               = azurerm_storage_account.datalake.id
  role_definition_name = "Reader"
  principal_id        = azurerm_synapse_workspace.syn[0].identity[0].principal_id
}

# Optional: Microsoft Purview (Data Governance)
resource "azurerm_purview_account" "purview" {
  count               = var.create_purview ? 1 : 0
  name                = "pv-${var.project_name}-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  tags                = var.tags

  identity {
    type = "SystemAssigned"
  }
}
