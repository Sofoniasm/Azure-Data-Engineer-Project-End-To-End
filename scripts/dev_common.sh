#!/usr/bin/env bash
set -euo pipefail

# Setup Terraform plugin cache to avoid repeated downloads
export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
mkdir -p "$TF_PLUGIN_CACHE_DIR"

# Ensure Azure CLI is logged in and pick current subscription/tenant
if ! az account show >/dev/null 2>&1; then
  echo "Azure CLI not logged in. Run: az login" >&2
  exit 1
fi

export ARM_SUBSCRIPTION_ID="${ARM_SUBSCRIPTION_ID:-$(az account show --query id -o tsv)}"
export ARM_TENANT_ID="${ARM_TENANT_ID:-$(az account show --query tenantId -o tsv)}"

echo "Using Subscription: $ARM_SUBSCRIPTION_ID"
echo "Using Tenant:        $ARM_TENANT_ID"

# Ensure Azure Resource Providers are registered for the services we use
"$(cd "$(dirname "$0")" && pwd)"/register_rps.sh
