#!/usr/bin/env bash
# scripts/azure_cli.sh
# Create Azure resources for DimDim Web App + Azure SQL + App Insights

# ========= USER VARS =========
RESOURCE_GROUP="${1:-rg-dimdim}"
LOCATION="${2:-brazilsouth}"
SQL_SERVER="${3:-sqldimdim$RANDOM}"
SQL_ADMIN="${4:-sqladminuser}"
SQL_PASSWORD="${5:-ChangeThis!123}"  # change in real use
SQL_DB="${6:-sqldb-dimdim}"
APP_SERVICE_PLAN="${7:-plan-dimdim}"
WEBAPP_NAME="${8:-app-dimdim-$RANDOM}"
APPINSIGHTS_NAME="${9:-appi-dimdim-$RANDOM}"
# =============================

set -e

echo "Creating resource group..."
az group create -n "$RESOURCE_GROUP" -l "$LOCATION"

echo "Creating Azure SQL Server..."
az sql server create   -g "$RESOURCE_GROUP"   -n "$SQL_SERVER"   -u "$SQL_ADMIN"   -p "$SQL_PASSWORD"

echo "Allow Azure services to access SQL Server..."
az sql server firewall-rule create   -g "$RESOURCE_GROUP"   -s "$SQL_SERVER"   -n "AllowAzureServices"   --start-ip-address 0.0.0.0   --end-ip-address 0.0.0.0

echo "Creating Azure SQL Database..."
az sql db create   -g "$RESOURCE_GROUP"   -s "$SQL_SERVER"   -n "$SQL_DB"   --service-objective S0

echo "Connection string (ADO.NET):"
CONN_STR="Server=tcp:${SQL_SERVER}.database.windows.net,1433;Initial Catalog=${SQL_DB};Persist Security Info=False;User ID=${SQL_ADMIN};Password=${SQL_PASSWORD};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
echo "$CONN_STR"

echo "Creating App Service Plan..."
az appservice plan create   -g "$RESOURCE_GROUP"   -n "$APP_SERVICE_PLAN"   --sku B1   --is-linux

echo "Creating Web App (.NET 8)..."
az webapp create   -g "$RESOURCE_GROUP"   -p "$APP_SERVICE_PLAN"   -n "$WEBAPP_NAME"   --runtime "DOTNET|8.0"

echo "Create Application Insights (classic) and link to Web App..."
az monitor app-insights component create   -g "$RESOURCE_GROUP"   -a "$APPINSIGHTS_NAME"   -l "$LOCATION"

echo "Linking App Insights to Web App..."
INSTR_KEY=$(az monitor app-insights component show -g "$RESOURCE_GROUP" -a "$APPINSIGHTS_NAME" --query instrumentationKey -o tsv)
az webapp config appsettings set   -g "$RESOURCE_GROUP" -n "$WEBAPP_NAME"   --settings "APPLICATIONINSIGHTS_CONNECTION_STRING=InstrumentationKey=${INSTR_KEY}" "APPINSIGHTS_INSTRUMENTATIONKEY=${INSTR_KEY}"

echo "Setting connection string in Web App..."
az webapp config connection-string set   -g "$RESOURCE_GROUP" -n "$WEBAPP_NAME"   -t SQLServer   -s DefaultConnection="$CONN_STR"

echo "Done. Use the GitHub Actions workflow or VS Publish to deploy the app:"
echo "  https://${WEBAPP_NAME}.azurewebsites.net/swagger"
