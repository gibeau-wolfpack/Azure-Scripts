#!/bin/bash

# Output file
output="azure_role_assignments.csv"

# Write CSV header
echo "Subscription,Scope,RoleDefinitionName,PrincipalName,PrincipalType,AssigneeId" > $output

# Loop through subscriptions
for sub in $(az account list --query "[].id" -o tsv); do
  echo "=== Processing Subscription: $sub ==="
  az account set --subscription $sub

  # Get role assignments for this subscription
  az role assignment list --all -o json | \
  jq -r --arg sub "$sub" '.[] | [
      $sub,
      .scope,
      .roleDefinitionName,
      .principalName,
      .principalType,
      .principalId
    ] | @csv' >> $output
done