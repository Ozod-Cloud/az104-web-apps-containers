#!/bin/bash
set -e

RG=az104-rg9
PLAN=az104-plan9
AS=az104-plan9-autoscale
WEBAPP=$(az webapp list -g $RG --query "[0].name" -o tsv)
PROD_URL=$(az webapp show -g $RG -n $WEBAPP --query defaultHostName -o tsv)
echo "Web app: $WEBAPP"

# ---------- Task 4: Swap staging -> production ----------
echo "Swapping staging with production (up to 5 minutes)..."
az webapp deployment slot swap -g $RG -n $WEBAPP --slot staging --target-slot production -o none
echo "Swap completed"
echo "--- Production response ---"
curl -s --max-time 15 https://$PROD_URL; echo

# ---------- Task 5: Autoscale on App Service plan ----------
az monitor autoscale create -g $RG -n $AS \
  --resource $PLAN --resource-type Microsoft.Web/serverfarms \
  --min-count 1 --max-count 2 --count 1 -o none
echo "Autoscale $AS created (min 1, max 2, default 1)"

az monitor autoscale rule create -g $RG --autoscale-name $AS \
  --condition "CpuPercentage > 10 avg 1m" --timegrain "max 1m" \
  --scale out 1 --cooldown 5 -o none
echo "Rule added: CPU > 10% -> +1 instance"

az monitor autoscale rule list -g $RG --autoscale-name $AS \
  --query "[].{Metric:metricTrigger.metricName, Op:metricTrigger.operator, Threshold:metricTrigger.threshold, Grain:metricTrigger.timeGrain, Stat:metricTrigger.statistic, Action:scaleAction.direction, Value:scaleAction.value}" -o table

# Load test: 4 parallel request loops
echo "Starting load test..."
for n in 1 2 3 4; do
  ( while true; do curl -s -o /dev/null https://$PROD_URL; done ) &
done

# Watch instance count (max ~10 min)
for i in $(seq 1 20); do
  COUNT=$(az appservice plan show -g $RG -n $PLAN --query sku.capacity -o tsv)
  echo "$(date +%H:%M:%S)  Active instances: $COUNT"
  if [ "$COUNT" -ge 2 ]; then
    echo "Autoscale worked: instances increased to $COUNT"
    break
  fi
  sleep 30
done

# Stop load test (same as Ctrl+C in the lab)
kill $(jobs -p) 2>/dev/null || true
echo "Load test stopped"