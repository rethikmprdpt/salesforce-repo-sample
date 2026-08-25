# Creates a scratch org, deploys all nw-* packages in dependency order, and seeds sample data.
# Usage: .\scripts\create-scratch-org.ps1 [-Alias nw-scratch]
param(
    [string]$Alias = "nw-scratch"
)

$ErrorActionPreference = "Stop"

Write-Host "Creating scratch org '$Alias' from config/project-scratch-def.json..."
sf org create scratch --definition-file config/project-scratch-def.json --alias $Alias --set-default --duration-days 7

# Dependency order matches sfdx-project.json's packageDirectories.
$Packages = @(
    "packages/nw-core",
    "packages/nw-subscriber-account",
    "packages/nw-order-provisioning",
    "packages/nw-care-field-service",
    "packages/nw-retention-loyalty",
    "packages/nw-integration-mocks"
)

foreach ($pkg in $Packages) {
    Write-Host "Deploying $pkg..."
    sf project deploy start --source-dir $pkg --target-org $Alias
}

# NOTE: this repo does not define any Permission Sets (known gap — see README). Assign
# whatever standard/admin permission is appropriate for your scratch org, e.g.:
#   sf org assign permset --name <YourPermSetName> --target-org $Alias

Write-Host "Importing sample subscriber data..."
sf data tree import --plan data/plans/subscriber-seed-plan.json --target-org $Alias

Write-Host "Scratch org '$Alias' is ready."
