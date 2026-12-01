#!/bin/bash
set -e

RG=az104-rg9
LOCATION=centralus
PLAN=az104-plan9
WEBAPP=az104-webapp$RANDOM$RANDOM

# Resource group
az group create -n $RG -l $LOCATION -o table

# App Service plan: Linux, Standard S1
az appservice plan create -g $RG -n $PLAN -l $LOCATION --is-linux --sku S1 -o none
echo "App Service plan $PLAN (S1, Linux) created"

# Web app: Code, PHP 8.2
az webapp create -g $RG -p $PLAN -n $WEBAPP --runtime "PHP:8.2" -o none
echo "Web app $WEBAPP created"

# Verify
az webapp show -g $RG -n $WEBAPP --query "{Name:name, State:state, Location:location, Runtime:siteConfig.linuxFxVersion, URL:defaultHostName}" -o table
az appservice plan show -g $RG -n $PLAN --query "{Plan:name, Sku:sku.name, Tier:sku.tier, Linux:reserved}" -o table
