#!/usr/bin/env bash
# Creates an Azure Container Registry using the Azure Resource Manager REST API.
# Reads its settings from scripts/.env (see .env.example).
set -euo pipefail

set -a
source "$(dirname "$0")/.env"
set +a

# 1. Get an access token (client credentials flow)
TOKEN=$(curl -sS -X POST "https://login.microsoftonline.com/$TENANT_ID/oauth2/v2.0/token" \
  --data-urlencode "grant_type=client_credentials" \
  --data-urlencode "client_id=$CLIENT_ID" \
  --data-urlencode "client_secret=$CLIENT_SECRET" \
  --data-urlencode "scope=https://management.azure.com/.default" \
  | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')

# 2. Create the registry (the resource group must already exist)
curl -sS -X PUT \
  "https://management.azure.com/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.ContainerRegistry/registries/$REGISTRY_NAME?api-version=2023-07-01" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"location\":\"$LOCATION\",\"sku\":{\"name\":\"$SKU\"}}"
echo
