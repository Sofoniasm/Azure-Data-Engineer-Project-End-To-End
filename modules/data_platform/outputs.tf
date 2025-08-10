output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "storage_account_name" {
  value = azurerm_storage_account.datalake.name
}

output "data_factory_name" {
  value = azurerm_data_factory.adf.name
}

output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}

output "eventhub_namespace_name" {
  value       = try(azurerm_eventhub_namespace.ehns[0].name, null)
  description = "Event Hub Namespace name (if created)"
}

output "databricks_workspace_name" {
  value       = try(azurerm_databricks_workspace.dbw[0].name, null)
  description = "Databricks workspace name (if created)"
}

output "synapse_workspace_name" {
  value       = try(azurerm_synapse_workspace.syn[0].name, null)
  description = "Synapse workspace name (if created)"
}

output "purview_account_name" {
  value       = try(azurerm_purview_account.purview[0].name, null)
  description = "Purview account name (if created)"
}
