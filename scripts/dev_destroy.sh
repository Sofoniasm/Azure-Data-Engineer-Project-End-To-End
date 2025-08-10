#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/dev_common.sh"
terraform -chdir="${SCRIPT_DIR}/../environments/dev" destroy -auto-approve -var-file=terraform.tfvars "$@"
