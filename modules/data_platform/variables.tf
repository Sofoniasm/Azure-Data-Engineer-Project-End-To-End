variable "project_name" {
  type = string
  description = "Short name for the project/environment (e.g., adep-dev)"
}

variable "location" {
  type        = string
  description = "Azure region (e.g., eastus)"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Resource tags"
}

variable "create_eventhub" {
  type        = bool
  default     = true
  description = "Whether to create an Event Hubs namespace and event hub"
}

variable "create_sample_pipeline" {
  type        = bool
  default     = true
  description = "Create a sample ADF pipeline for validation"
}

variable "log_analytics_sku" {
  type        = string
  default     = "PerGB2018"
  description = "SKU for Log Analytics Workspace"
}

variable "enable_budget" {
  type        = bool
  default     = true
  description = "Create a small subscription budget for cost guardrails (dev)"
}

variable "budget_amount" {
  type        = number
  default     = 25
  description = "Monthly budget amount in USD for dev/test"
}

variable "create_databricks" {
  type        = bool
  default     = true
  description = "Whether to create an Azure Databricks workspace"
}

variable "databricks_sku" {
  type        = string
  default     = "standard"
  description = "Databricks workspace SKU: standard|premium|trial"
}

variable "create_synapse" {
  type        = bool
  default     = true
  description = "Whether to create an Azure Synapse workspace (dev minimal)"
}

variable "synapse_sql_admin_login" {
  type        = string
  default     = "sqladmin"
  description = "Synapse SQL administrator login (dev/test)"
}

variable "synapse_location" {
  type        = string
  default     = ""
  description = "Optional override region for Synapse if default location blocks provisioning"
}

variable "create_purview" {
  type        = bool
  default     = false
  description = "Whether to create Microsoft Purview account (costly; off by default)"
}
