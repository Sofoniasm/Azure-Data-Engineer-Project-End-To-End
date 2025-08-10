terraform {
  required_version = ">= 1.4.0"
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
  # For teams/CI, switch to remote backend (Azure Storage) instead of local state.
  # backend "local" {}
}
provider "azurerm" {
  features {}
}
