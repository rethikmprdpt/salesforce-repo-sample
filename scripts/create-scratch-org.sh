#!/usr/bin/env bash
# Creates a scratch org, deploys all nw-* packages in dependency order, and seeds sample data.
# Usage: scripts/create-scratch-org.sh [alias]
set -euo pipefail

ALIAS="${1:-nw-scratch}"

echo "Creating scratch org '${ALIAS}' from config/project-scratch-def.json..."
sf org create scratch --definition-file config/project-scratch-def.json --alias "${ALIAS}" --set-default --duration-days 7

# Dependency order matches sfdx-project.json's packageDirectories.
PACKAGES=(
  "packages/nw-core"
  "packages/nw-subscriber-account"
  "packages/nw-order-provisioning"
  "packages/nw-care-field-service"
  "packages/nw-retention-loyalty"
  "packages/nw-integration-mocks"
)

for pkg in "${PACKAGES[@]}"; do
  echo "Deploying ${pkg}..."
  sf project deploy start --source-dir "${pkg}" --target-org "${ALIAS}"
done

# NOTE: this repo does not define any Permission Sets (known gap — see README). Assign
# whatever standard/admin permission is appropriate for your scratch org, e.g.:
#   sf org assign permset --name <YourPermSetName> --target-org "${ALIAS}"

echo "Importing sample subscriber data..."
sf data tree import --plan data/plans/subscriber-seed-plan.json --target-org "${ALIAS}"

echo "Scratch org '${ALIAS}' is ready."
