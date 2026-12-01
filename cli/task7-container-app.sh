#!/bin/bash
set -e

RG=az104-rg9
LOCATION=eastus
ENV=my-environment
APP=my-app
IMAGE=mcr.microsoft.com/k8se/quickstart:latest

# Prerequisites: CLI extension + resource providers
az extension add --name containerapp --upgrade -y --only-show-errors
az provider register -n Microsoft.App --wait
az provider register -n Microsoft.OperationalInsights --wait
echo "Providers registered"

# Task 1: Container Apps environment (3-5 minutes)
echo "Creating environment $ENV..."
az containerapp env create -g $RG -n $ENV -l $LOCATION -o none
echo "Environment $ENV created"

# Task 1: Container app with quickstart image, external ingress on port 80
az containerapp create -g $RG -n $APP --environment $ENV \
  --image $IMAGE --target-port 80 --ingress external -o none
echo "Container app $APP created"

# Task 2: Verify
az containerapp show -g $RG -n $APP \
  --query "{Name:name, State:properties.runningStatus, Provisioning:properties.provisioningState, URL:properties.configuration.ingress.fqdn}" -o table

APP_URL=$(az containerapp show -g $RG -n $APP --query properties.configuration.ingress.fqdn -o tsv)
echo "--- Response from https://$APP_URL ---"
curl -s --max-time 20 https://$APP_URL | grep -i -o "<title>.*</title>" || true