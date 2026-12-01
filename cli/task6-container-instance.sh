#!/bin/bash
set -e

RG=az104-rg9
LOCATION=eastus
ACI=az104-c1
IMAGE=mcr.microsoft.com/azuredocs/aci-helloworld:latest
DNS=az104-aci$RANDOM$RANDOM

# Make sure the ACI provider is registered
az provider register -n Microsoft.ContainerInstance --wait

# Lab 09b Task 1: Deploy container instance (public, DNS label, port 80)
echo "Creating container $ACI (2-3 minutes)..."
az container create -g $RG -n $ACI -l $LOCATION \
  --image $IMAGE --os-type Linux \
  --cpu 1 --memory 1.5 \
  --ip-address Public --dns-name-label $DNS --ports 80 -o none
echo "Container $ACI created"

# Lab 09b Task 2: Test and verify
az container show -g $RG -n $ACI \
  --query "{Name:name, State:instanceView.state, OS:osType, IP:ipAddress.ip, FQDN:ipAddress.fqdn}" -o table

FQDN=$(az container show -g $RG -n $ACI --query ipAddress.fqdn -o tsv)
echo "--- Response from http://$FQDN ---"
curl -s --max-time 15 http://$FQDN | grep -i -o "<h1>.*</h1>" || curl -s --max-time 15 http://$FQDN | head -20

echo "--- Container logs ---"
az container logs -g $RG -n $ACI