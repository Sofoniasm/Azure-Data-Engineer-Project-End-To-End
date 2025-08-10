variable "project_name" {
	type = string
}

variable "location" {
	type = string
}

variable "tags" {
	type    = map(string)
	default = {}
}

variable "create_eventhub" {
	type    = bool
	default = true
}

variable "create_sample_pipeline" {
	type    = bool
	default = false
}

variable "create_synapse" {
	type    = bool
	default = true
}

variable "create_purview" {
	type    = bool
	default = false
}

variable "subscription_id" {
	type    = string
	default = ""
}

variable "tenant_id" {
	type    = string
	default = ""
}
