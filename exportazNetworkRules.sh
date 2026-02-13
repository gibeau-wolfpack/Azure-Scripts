#!/bin/bash

# Output file
output="nsg_rules.csv"
echo "Subscription,ResourceGroup,NSG,RuleName,Priority,Access,Direction,Protocol,Source,SourcePort,Destination,DestinationPort" > $output

# Loop through subscriptions
for sub in $(az account list --query "[].id" -o tsv); do
  echo "=== Subscription: $sub ==="
  az account set --subscription $sub

  # Loop through NSGs
  for nsg in $(az network nsg list --query "[].name" -o tsv); do
    rg=$(az network nsg list --query "[?name=='$nsg'].resourceGroup" -o tsv)

    # Get NSG rules in JSON and format
    az network nsg rule list --nsg-name $nsg --resource-group $rg -o json |
      jq -r --arg sub "$sub" --arg rg "$rg" --arg nsg "$nsg" \
      '.[] | [$sub, $rg, $nsg, .name, (.priority|tostring), .access, .direction, .protocol, .sourceAddressPrefix, .sourcePortRange, .destinationAddressPrefix, .destinationPortRange] | @csv' \
      >> $output
  done
done