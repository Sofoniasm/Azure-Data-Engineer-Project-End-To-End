#!/usr/bin/env bash
set -euo pipefail

RPS=(
  Microsoft.Storage
  Microsoft.KeyVault
  Microsoft.EventHub
  Microsoft.DataFactory
  Microsoft.Synapse
  Microsoft.Databricks
  Microsoft.Purview
  Microsoft.OperationalInsights
  Microsoft.Insights
)

for rp in "${RPS[@]}"; do
  state=$(az provider show --namespace "$rp" --query registrationState -o tsv || echo "NotRegistered")
  if [[ "$state" != "Registered" ]]; then
    echo "Registering $rp ..."
    az provider register --namespace "$rp" --wait || true
  else
    echo "$rp already Registered"
  fi
done

# Verify final states
for rp in "${RPS[@]}"; do
  state=$(az provider show --namespace "$rp" --query registrationState -o tsv || true)
  echo "$rp => $state"
  if [[ "$state" != "Registered" ]]; then
    echo "WARNING: $rp not Registered yet. You may need to re-run this script or wait a few minutes."
  fi
done
