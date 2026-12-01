#!/bin/bash
set -e

RG=az104-rg9
SLOT=staging
REPO=https://github.com/Azure-Samples/php-docs-hello-world
WEBAPP=$(az webapp list -g $RG --query "[0].name" -o tsv)
echo "Web app: $WEBAPP"

# Task 2: Create staging slot (do not clone settings)
az webapp deployment slot create -g $RG -n $WEBAPP --slot $SLOT -o none
echo "Slot '$SLOT' created"
az webapp deployment slot list -g $RG -n $WEBAPP --query "[].{Slot:name, State:state}" -o table

PROD_URL=$(az webapp show -g $RG -n $WEBAPP --query defaultHostName -o tsv)
STAGING_URL=$(az webapp show -g $RG -n $WEBAPP --slot $SLOT --query defaultHostName -o tsv)
echo "Production domain: https://$PROD_URL"
echo "Staging domain:    https://$STAGING_URL"

# Task 3: Deployment Center on staging slot - External Git, branch master
az webapp deployment source config -g $RG -n $WEBAPP --slot $SLOT \
  --repo-url $REPO --branch master --manual-integration -o none
echo "External Git configured on '$SLOT'"
az webapp deployment source show -g $RG -n $WEBAPP --slot $SLOT \
  --query "{Repo:repoUrl, Branch:branch, Manual:isManualIntegration}" -o table

# Verify staging shows Hello World (retry up to ~2 min)
echo "--- Testing staging slot ---"
for i in $(seq 1 12); do
  RESULT=$(curl -s --max-time 10 https://$STAGING_URL || true)
  if echo "$RESULT" | grep -q "Hello World"; then
    echo "Staging response: $RESULT"
    break
  fi
  echo "Waiting for deployment... ($i/12)"
  sleep 10
done