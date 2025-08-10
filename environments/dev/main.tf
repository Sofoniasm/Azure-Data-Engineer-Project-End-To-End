module "data_platform" {
  source                 = "../../modules/data_platform"
  project_name           = var.project_name
  location               = var.location
  tags                   = var.tags
  create_eventhub        = var.create_eventhub
  create_sample_pipeline = var.create_sample_pipeline
  create_databricks      = true
  databricks_sku         = "standard"
  create_synapse         = var.create_synapse
  synapse_sql_admin_login = "sqladmin"
  synapse_location       = "westus2"
  create_purview         = var.create_purview
}
