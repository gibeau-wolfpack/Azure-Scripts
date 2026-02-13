#!/bin/bash

# Output file
output="storage_containers_public_access.csv"

# Write CSV header
echo "Subscription,ResourceGroup,StorageAccount,ContainerName,PublicAccess" > $output

# Loop through subscriptions
for sub in $(az account list --query "[].id" -o tsv); do
  echo "=== Processing Subscription: $sub ==="
  az account set --subscription $sub

  # Get all storage accounts in this subscription
  accounts=$(az storage account list --query "[].{name:name, rg:resourceGroup}" -o tsv)

  while IFS=$'\t' read -r account rg; do
    if [ -n "$account" ]; then
      echo "  Checking Storage Account: $account (RG: $rg)"
      
      # List containers and public access settings
      containers=$(az storage container list \
        --account-name "$account" \
        --auth-mode login \
        --query "[].{Name:name, Access:properties.publicAccess}" -o tsv 2>/dev/null)

      while IFS=$'\t' read -r cname access; do
        echo "$sub,$rg,$account,$cname,$access" >> $output
      done <<< "$containers"

    fi
  done <<< "$accounts"

done