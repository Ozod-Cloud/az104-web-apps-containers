# AZ-104 Lab 09 – Web Apps, Container Instances and Container Apps (CLI)

Hands-on lab from the Microsoft AZ-104 course, completed with **Azure CLI** instead of the portal.
Goal: deploy and scale PaaS web apps and run containers without managing servers.

## Tasks

| Lab | What was done | File |
|---|---|---|
| 09a – Task 1 | App Service plan (Linux, **Standard S1**) and PHP 8.2 web app in Central US | `cli/task1-webapp.sh` |
| 09a – Task 2-3 | **Staging deployment slot**, code deployed from external Git (`php-docs-hello-world`), verified "Hello World!" | `cli/task2-3-staging-slot.sh` |
| 09a – Task 4-5 | **Slot swap** staging → production, **autoscale** rule (CPU > 10% → +1 instance, min 1 / max 2), load test scaled 1 → 2 instances | `cli/task4-5-swap-autoscale.sh` |
| 09b | **Azure Container Instance** from `aci-helloworld` image with public DNS label, tested with curl and container logs | `cli/task6-container-instance.sh` |
| 09c | **Container Apps environment** `my-environment` and container app `my-app` with external HTTPS ingress | `cli/task7-container-app.sh` |

## Key concepts

- **App Service plan vs web app** – the plan defines compute (size, OS, instances); apps run on it.
- **Deployment slots + swap** – test in staging, then swap to production with zero downtime and instant rollback.
- **Scale up vs scale out** – bigger plan tier vs more instances; autoscale rules automate scale out.
- **ACI** – fastest way to run a single container; billed per second; good for short-lived jobs.
- **Container Apps** – serverless containers on managed Kubernetes, with built-in HTTPS ingress and scale-to-zero.

## Real-world issues I hit

- **ACI stuck in `Creating` in East US for 20+ minutes** (`ContainerGroupDeploymentNotReady`, HTTP 000) – regional capacity issue; redeployed in **Central US**, which worked in ~2 minutes.
- **`curl https://` to ACI returned nothing** – ACI listened only on port 80, so `http://` was required (Container Apps, by contrast, provides HTTPS automatically).
- **Typos in resource names** (`az104-cl1` vs `az104-c1`) → `ResourceNotFound`; a good reminder to copy names instead of retyping them.
- **Autoscale warning "no scale in rules"** – expected in the lab; in production a matching scale-in rule should be added to control cost.

## Skills demonstrated

Azure CLI · Bash scripting · App Service · Deployment slots · Autoscale · Azure Container Instances · Azure Container Apps · Log Analytics · Git/GitHub
