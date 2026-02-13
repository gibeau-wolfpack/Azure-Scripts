#!/bin/bash

# Output file
output="webapp_min_tls.csv"

# Write CSV header
echo "Subscription,ResourceGroup,AppName,MinTlsVersion" > $output

# Loop through all subscriptions
for sub in $(az account list --query "[].id" -o tsv); do
  echo "=== Processing Subscription: $sub ==="
  az account set --subscription $sub

  # Get all web apps in the subscription
  apps=$(az webapp list --query "[].{name:name, rg:resourceGroup}" -o tsv)

  while IFS=$'\t' read -r app rg; do
    if [ -n "$app" ]; then
      # Get the minTlsVersion for each app
      tls=$(az webapp config show --name "$app" --resource-group "$rg" --query "minTlsVersion" -o tsv)
      echo "$sub,$rg,$app,$tls" >> $output
    fi
  done <<< "$apps"

done