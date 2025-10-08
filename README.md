# DimDim – Web App + Azure SQL (PaaS)

Projeto pronto para **2º Checkpoint – Aplicações e Banco em Nuvem (DimDim)**:
- **.NET 8 Minimal API**
- **EF Core** com **SQL Server**
- **Azure App Service** (Web App) + **Azure SQL** + **Application Insights**
- **CI/CD** com **GitHub Actions**

> ATENÇÃO AOS ITENS OBRIGATÓRIOS DO ENUNCIADO (DDL, How-To, App Insights, operações no Banco, etc.).

## Arquitetura
- `src/DimDim.Api`: API com endpoints de Clientes e Contas (relação 1:N).
- `scripts/ddl.sql`: DDL com tabelas e *seed*.
- `scripts/azure_cli.sh`: Criação dos recursos Azure via CLI.
- `.github/workflows/azure-webapps-dotnet.yml`: pipeline de build & deploy.

## Modelos
- **Cliente**: Id, Nome, Email, Telefone
- **Conta**: Id, NumeroConta, Saldo, ClienteId (FK -> Cliente)

## Como rodar localmente
1. Requisitos: .NET 8 SDK, SQL Server local ou remoto (ou Azure SQL).
2. Ajuste a connection string em `src/DimDim.Api/appsettings.json`.
3. Restore/Build/Run:
   ```bash
   dotnet restore src/DimDim.Api/DimDim.Api.csproj
   dotnet run --project src/DimDim.Api/DimDim.Api.csproj
   ```
4. Acesse `http://localhost:5080/swagger`.

## Provisionar Azure (PaaS)
> É necessário **Azure CLI** autenticado (`az login`).

```bash
chmod +x scripts/azure_cli.sh
./scripts/azure_cli.sh rg-dimdim brazilsouth sqldimdim123 sqladminuser 'ChangeThis!123' sqldb-dimdim plan-dimdim app-dimdim-123 appi-dimdim-123
```

Anote:
- **Connection String** (impresso pelo script).
- **Web App** URL: `https://<app-name>.azurewebsites.net/swagger`

## Configurar CI/CD (GitHub Actions)
1. Crie um repositório e faça push deste projeto.
2. No portal Azure, **Baixe o Publish Profile** do Web App.
3. Em **Settings > Secrets and variables > Actions**:
   - `AZURE_WEBAPP_NAME` = nome do Web App
   - `AZURE_PUBLISH_PROFILE` = conteúdo do publish profile (XML)
4. Commit na branch `main` dispara o deploy.

## Application Insights
- O script cria e vincula o **App Insights**.
- No Portal do Azure:
  - Abra o recurso do **Application Insights** e verifique **Live Metrics**, **Falhas**, **Performance**.
  - No **Web App > Application Insights**, valide que está **Conectado**.

## Endpoints (Swagger)
- `GET /clientes`
- `GET /clientes/{id}`
- `POST /clientes`
- `PUT /clientes/{id}`
- `DELETE /clientes/{id}`
- `GET /contas`
- `GET /clientes/{clienteId}/contas`
- `POST /contas`
- `PUT /contas/{id}/saldo?novoSaldo=123.45`
- `DELETE /contas/{id}`

Exemplos de chamadas: veja `samples.api.http` (VS Code REST Client).

## Vídeo (roteiro sugerido)
1. Explicar objetivo e arquitetura.
2. Criar recursos via `azure_cli.sh` (ou mostrar que já existem).
3. Configurar Secrets no GitHub e rodar CI/CD.
4. Abrir Swagger público e executar: `POST /clientes`, `POST /contas`, `PUT saldo`, `GET` para listar.
5. Mostrar dados persistidos no **Azure SQL** (via *Query Editor* no portal).
6. Abrir **Application Insights**: requisições, falhas, tempos de resposta.

## PDF final
Crie `<grupo>_webapp.pdf` com:
- Integrantes (Nome + RM)
- Links: GitHub e Vídeo
- Prints:
  - Recursos no Azure
  - Swagger executando
  - Azure SQL com registros
  - Application Insights (gráficos)
  - Pipeline do GitHub Actions

## Observações
- Não reutilize CP anteriores nem Sprint 3.
- Caso opte por Java, a arquitetura é equivalente (Spring Boot + Azure App Service + Azure SQL + App Insights Java agent).

Bom checkpoint! :rocket:
