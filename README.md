# Azure Data Engineering Platform (Dev/Test)

This repo provisions a cost-optimized, reusable Azure data platform for dev/test using Terraform. It includes:
- Core infra: Resource Group, ADLS Gen2 (Data Lake), Azure Data Factory (managed identity), Event Hubs (Basic), Key Vault, Log Analytics.
- Azure Databricks workspace (dev minimal) and Azure Synapse workspace (serverless-oriented dev).
- Sample ADF pipeline (Wait activity) to validate deployments end-to-end.
- Reusable Terraform module (`modules/data_platform`) for multi-project setups.
- CI skeleton for Terraform (GitHub Actions) you can enable later.

## Architecture (dev/test)
- Storage: ADLS Gen2 with `raw` and `curated` containers.
- Orchestration: Azure Data Factory with system-assigned managed identity.
- Streaming ingress (optional): Azure Event Hubs (Basic, 1 TU).
- Compute: Azure Databricks and Azure Synapse (workspace-only for dev).
- Secrets: Azure Key Vault (soft-delete on, purge protection off for dev).
- Observability: Log Analytics + Diagnostic settings for ADF.

## Prerequisites
- Azure subscription and permissions to create resources.
- Terraform >= 1.4 installed locally.
- Azure CLI logged in (`az login`).

## Quickstart (Dev/Test)
1) Adjust variables in `environments/dev/terraform.tfvars`.
2) Initialize and plan:
```bash
terraform -chdir=environments/dev init
terraform -chdir=environments/dev plan -var-file=terraform.tfvars
```
3) Apply:
```bash
terraform -chdir=environments/dev apply -auto-approve -var-file=terraform.tfvars
```
4) Tear down when done:
```bash
terraform -chdir=environments/dev destroy -auto-approve -var-file=terraform.tfvars
```

### One-click via VS Code Tasks
- Open Command Palette > Run Task > pick:
	- Terraform: Init (dev)
	- Terraform: Plan (dev)
	- Terraform: Apply (dev)
	- Terraform: Destroy (dev)

These tasks call scripts in `scripts/` that automatically pick your Azure subscription/tenant from the Azure CLI and set up a Terraform plugin cache to avoid repeated downloads.

Notes
- This uses local Terraform state for simplicity. For teams/CI, configure an Azure Storage backend.
- Databricks and Synapse are omitted to keep costs and complexity low. You can add them as separate modules later.

## Reusing for multiple projects
- Copy `environments/dev` to `environments/<project>` and change the `project_name` and tags.
- The shared module supports multiple, isolated deployments by name.

## Costs (ballpark)
- With small/default SKUs and light usage: ~$50–$150/month. Shut down when idle to save more.

## Security
- Key Vault soft delete is enabled. RBAC and access policies are minimal for dev; harden for prod.

## Repository structure
```
.
├─ environments/
│  └─ dev/
│     ├─ main.tf
│     ├─ providers.tf
│     ├─ variables.tf
│     ├─ outputs.tf
│     └─ terraform.tfvars
├─ modules/
│  └─ data_platform/
│     ├─ main.tf
│     ├─ variables.tf
│     ├─ outputs.tf
│     └─ adf/pipelines/sample_wait_pipeline.json
├─ .github/workflows/terraform.yml (optional CI skeleton)
└─ .gitignore
```

## Next steps
- Add Data Factory pipelines and datasets per project.
- Wire CI to use OIDC with Azure for plan/apply.
- Add Databricks or Synapse modules when ready.
# Azure-Data-Engineer-Project-End-To-End
# Azure-Data-Engineer-Project-End-To-End
