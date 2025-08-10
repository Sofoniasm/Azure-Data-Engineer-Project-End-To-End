#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/dev_common.sh"

attempts=0
max_attempts=3
while (( attempts < max_attempts )); do
	if terraform -chdir="${SCRIPT_DIR}/../environments/dev" apply -auto-approve -parallelism=6 -var-file=terraform.tfvars "$@"; then
		exit 0
	fi
	attempts=$((attempts+1))
	echo "Apply failed (attempt $attempts/$max_attempts). Retrying in 20s..." >&2
	sleep 20
done

echo "Apply failed after $max_attempts attempts." >&2
exit 1
