#!/bin/bash

# Output file
output="diagnostic_settings.csv"

# Write CSV header
echo "Subscription,ResourceGroup,ResourceName,ResourceType,DiagnosticEnabled" > $output

# Loop through subscriptions
for sub in $(az account list --query "[].id" -o tsv); do
  echo "=== Processing Subscription: $sub ==="
  az account set --subscription $sub

  # Get all resources in the subscription
  resources=$(az resource list --query "[].{id:id, name:name, type:type, rg:resourceGroup}" -o tsv)

  while IFS=$'\t' read -r rid rname rtype rg; do
    if [ -n "$rid" ]; then
      echo "  Checking: $rname ($rtype)"
      
      # Query diagnostic settings
      diag=$(az monitor diagnostic-settings list --resource "$rid" -o json)

      if [ "$(echo $diag | jq length)" -gt 0 ]; then
        enabled="true"
      else
        enabled="false"
      fi

      echo "$sub,$rg,$rname,$rtype,$enabled" >> $output
    fi
  done <<< "$resources"

done