# Securing Back-end App Services with Private Endpoints

A working demo showing how to lock down a back-end Azure App Service so it's only accessible from a front-end App Service, using Private Endpoints and VNet Integration.

This accompanies the blog post: [Securing Back-end App Service Web Apps with Private Endpoints](https://markheath.net/post/2026/3/31/securing-backend-appservices-private-endpoints)

## Architecture

- **Frontend** — publicly accessible ASP.NET Core web app, VNet-integrated for outbound traffic
- **Backend** — ASP.NET Core API, blocked from public internet via access restrictions, reachable only through a Private Endpoint
- **Networking** — VNet with two subnets, Private Endpoint, Private DNS Zone

All resources deploy to a single resource group for easy cleanup.

## Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- An Azure subscription

## Deploy

```powershell
az login
.\deploy\deploy.ps1
```

This creates a resource group called `SecureBackendDemo` in UK South, deploys the Bicep infrastructure, builds both apps, and deploys them.

## Test

```powershell
.\deploy\test.ps1 -FrontendUrl <frontend-url> -BackendUrl <backend-url>
```

Verifies that the frontend can reach the backend, and that the backend returns 403 when accessed directly from the internet.

## Clean up

```powershell
az group delete -n SecureBackendDemo --yes --no-wait
```

## Cost

The networking overhead is ~$8/month on top of the App Service Plan (B1). See the [blog post](https://markheath.net/post/2026/3/31/securing-backend-appservices-private-endpoints) for a full breakdown.
