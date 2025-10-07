
# ApiMonetizationGateway

API gateway with API-key auth, per-second rate limiting, monthly quota, usage logging, and invoice generation. Includes BDD tests (Reqnroll/xUnit).

---

## Contents
- [Architecture](#architecture)
- [ER Diagram](#er-diagram)
- [Endpoints](#endpoints)
- [Middleware pipeline](#middleware-pipeline)
- [Local run](#local-run)
- [Docker](#docker)
  - [Dockerfile](#dockerfile)
  - [Build & run the image](#build--run-the-image)
  - [Docker Compose (API + SQL Server)](#docker-compose-api--sql-server)
- [Database objects](#database-objects)
- [Tests](#tests)
- [Project layout](#project-layout)
- [Troubleshooting](#troubleshooting)
- [Example requests](#example-requests)

---

## Architecture

```mermaid
flowchart TD
    Client[Client / Postman / Reqnroll tests] -->|X-Api-Key| API["ApiMonetizationGateway (ASP.NET Core)"]
    subgraph Pipeline["Middleware Pipeline"]
        AK["ApiKeyAuthMiddleware<br/>• validates API key<br/>• loads CustomerId, TierRps, TierMonthlyQuota"] --> RL["RateLimitMiddleware<br/>• calls sp_TryConsume<br/>• 429 + Retry-After on limit"]
        RL --> UL["UsageLoggingMiddleware<br/>• logs successful 2xx into ApiUsage"]
    end
    API --> Pipeline --> Ctrls["Controllers (/api/summary, /api/billing, /api/pro/reports)"]
    Ctrls -->|"EF Core"| DB["(SQL Server)"]
    DB -->|"Stored Proc"| SP["sp_TryConsume (RPS + monthly quota window)"]
    style DB fill:#eef5ff,stroke:#4671c6
    style SP fill:#fff7e6,stroke:#e0a100

```

---

## ER Diagram

```mermaid
erDiagram
    TIER ||--o{ CUSTOMER : has
    CUSTOMER ||--o{ APIUSAGE : generates
    CUSTOMER ||--o{ MONTHLYINVOICE : billed
    CUSTOMER ||--o{ RATELIMITWINDOW : "rate-limited by"
    APPUSER ||--o{ APIUSAGE : makes
    CUSTOMER ||--o{ APPUSER : owns

    TIER {
        int Id PK
        string Name UK
        int MonthlyQuota
        int RpsLimit
        decimal MonthlyPrice
        bool IsActive
    }

    CUSTOMER {
        int Id PK
        string Name
        guid ApiKey UK
        int TierId FK
        bool IsActive
    }

    APIUSAGE {
        int Id PK
        int CustomerId FK
        int AppUserId FK nullable
        string Endpoint
        datetime OccurredAt
    }

    MONTHLYINVOICE {
        int Id PK
        int CustomerId FK
        int Year
        int Month
        int TotalRequests
        decimal UnitPrice
        decimal FixedTierPrice
        decimal TotalAmount
        datetime GeneratedAt
    }

    RATELIMITWINDOW {
        int Id PK
        int CustomerId FK
        datetime WindowStartUtc
        int CountInWindow
        int Year
        int Month
        int MonthlyCount
    }

    APPUSER {
        int Id PK
        int CustomerId FK
        string Email
        bool IsActive
    }
```

---

## Endpoints

- `POST /api/summary`  
  Dummy endpoint used by tests to simulate work; returns `{ summary }`. Success responses (2xx) log usage (middleware).
- `GET /api/billing/usage/mtd`  
  Returns month-to-date usage per endpoint for the calling customer.
- `GET /api/billing/invoices/current`  
  Returns current month’s invoice summary (if generated).
- `POST /api/billing/invoices/recalculate`  
  Executes invoice recomputation (calls stored proc).
- `GET /api/tiers`  
  Simple public endpoint to test auth paths.
- `GET /api/pro/reports`  
  Pro-only endpoint to validate tier access control.

**Auth header:** `X-Api-Key: <guid>`

---

## Middleware pipeline

1. **ApiKeyAuthMiddleware**
   - Validates `X-Api-Key`, loads `CustomerId`, `TierRps`, `TierMonthlyQuota` into `HttpContext.Items`.
   - Returns **401** if key invalid/inactive (rate limiter should not run if auth fails).

2. **RateLimitMiddleware**
   - Calls `dbo.sp_TryConsume(@CustomerId,@NowUtc,@MaxRps,@MonthlyQuota,@Allowed OUTPUT,@Reason OUTPUT)`.
   - If not allowed → **429** with `Retry-After: 1` and payload:
     ```json
     { "error": { "code": "RateLimitExceeded", "message": "Too many requests." } }
     ```

3. **UsageLoggingMiddleware**
   - On successful **2xx**, inserts a row in `dbo.ApiUsage` with route path and timestamp.

> Order **matters**: Auth → RateLimit → Logging.

---

## Local run

**Prereqs**
- .NET 8 SDK
- SQL Server (local instance or container)
- Connection string in `appsettings.*.json` or env var:
  ```bash
  ConnectionStrings__Sql="Server=localhost,1433;Database=ApiGateway;User Id=sa;Password=Pass@word1!;TrustServerCertificate=True"
  ```

**Run**
```bash
dotnet restore
dotnet build
dotnet run --project ApiMonetizationGateway
```

Swagger: http://localhost:5111/swagger (or your configured port)

---

## Docker

### Dockerfile

Create `ApiMonetizationGateway/Dockerfile`:

```dockerfile
# ApiMonetizationGateway/Dockerfile
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
# Only copy the web project first to leverage layer caching
COPY ApiMonetizationGateway/*.csproj ApiMonetizationGateway/
RUN dotnet restore ApiMonetizationGateway/ApiMonetizationGateway.csproj
# Now copy the rest of the source
COPY . .
WORKDIR /src/ApiMonetizationGateway
RUN dotnet publish -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "ApiMonetizationGateway.dll"]
```

> **Build context:** run docker commands from the **repo root** (where the `.sln` lives) so the `COPY` instructions work.

### Build & run the image

```bash
# from repo root
docker build -t apimg -f ApiMonetizationGateway/Dockerfile .

docker run --rm -p 8080:8080 \
  -e ConnectionStrings__Sql="Server=host.docker.internal,1433;Database=ApiGateway;User Id=sa;Password=Pass@word1!;TrustServerCertificate=True" \
  apimg
```

Open Swagger: http://localhost:8080/swagger

### Docker Compose (API + SQL Server)

Create `docker-compose.yml` at repo root:

```yaml
version: "3.8"
services:
  sql:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      - ACCEPT_EULA=Y
      - SA_PASSWORD=Pass@word1!
    ports:
      - "1433:1433"
    healthcheck:
      test: ["CMD", "/opt/mssql-tools18/bin/sqlcmd", "-S", "localhost", "-U", "sa", "-P", "Pass@word1!", "-C", "-Q", "SELECT 1"]
      interval: 5s
      timeout: 2s
      retries: 20

  api:
    build:
      context: .
      dockerfile: ApiMonetizationGateway/Dockerfile
    environment:
      - ConnectionStrings__Sql=Server=sql,1433;Database=ApiGateway;User Id=sa;Password=Pass@word1!;TrustServerCertificate=True
      - ASPNETCORE_URLS=http://+:8080
    ports:
      - "8080:8080"
    depends_on:
      sql:
        condition: service_healthy
```

Run:
```bash
docker compose up --build
```

---

## Database objects

Minimum tables (created by EF migrations) and stored procs used by the app:

- **Tables:** `Tier`, `Customer`, `ApiUsage`, `MonthlyInvoice`, `RateLimitWindow`, `AppUser`.
- **Stored procs:**
  - `dbo.sp_TryConsume` – atomic RPS window + monthly counter check (middleware uses it).
  - `dbo.sp_GenerateMonthlyInvoices` – recomputes current month invoice (called by `/api/billing/invoices/recalculate`).

> Tests include a seed step that **clears** relevant tables and inserts default tiers:
> - `Free` (RPS=2, Quota=100, Price=0)
> - `Pro` (RPS=10, Quota=100000, Price=50)

---

## Tests

Run all tests:
```bash
dotnet test
```

Scenarios (Reqnroll):
- **Auth:** invalid API key → `401`.
- **Access control:** Free blocked from `/api/pro/reports` (`403`); Pro allowed (`200`).
- **Rate limit:** burst calls → `429` with `Retry-After` and error payload; monthly quota overflow → `429`.
- **Usage logging:** successful `/api/summary` writes to `ApiUsage`.
- **Billing:** recompute creates/updates `MonthlyInvoice`.

---

## Project layout

```
repo-root/
├─ ApiMonetizationGateway.sln
├─ ApiMonetizationGateway/
│  ├─ ApiMonetizationGateway.csproj
│  ├─ Controllers/
│  │  ├─ SummaryController.cs
│  │  ├─ BillingController.cs
│  │  └─ ReportsController.cs
│  ├─ Middleware/
│  │  ├─ ApiKeyAuthMiddleware.cs
│  │  ├─ RateLimitMiddleware.cs
│  │  └─ UsageLoggingMiddleware.cs
│  ├─ Data/ (DbContext, Entities, Migrations)
│  └─ Dockerfile
└─ ApiMonetizationGateway.Tests/
   ├─ ApiMonetizationGateway.Tests.csproj
   ├─ Features/*.feature
   └─ Steps/*.cs
```

---

## Troubleshooting

- **401 expected but receiving 429**  
  Ensure `RateLimitMiddleware` runs **after** `ApiKeyAuthMiddleware` and the auth middleware short-circuits with **401** for invalid keys.

- **“Cannot insert duplicate key row into `Tier`” during tests**  
  Your seed step should `DELETE` dependent tables **and** `dbo.Tier` before inserting `Free/Pro`.

- **RPS scenario flaky**  
  RPS window is second-based. If a test upgrades the tier and immediately sends a larger burst, add a short delay to cross the second boundary:
  ```csharp
  var now = DateTime.UtcNow;
  var delay = 1100 - now.Millisecond;
  await Task.Delay(Math.Max(delay, 300));
  ```

---

## Example requests

```http
# Summary (requires valid X-Api-Key)
POST http://localhost:8080/api/summary
Content-Type: application/json
X-Api-Key: 11111111-1111-1111-1111-111111111111

{ "text": "Short text." }
```

```http
# Pro-only report (should be 403 for Free, 200 for Pro)
GET http://localhost:8080/api/pro/reports
X-Api-Key: 22222222-2222-2222-2222-222222222222
```

```http
# Recalculate invoices
POST http://localhost:8080/api/billing/invoices/recalculate
X-Api-Key: 11111111-1111-1111-1111-111111111111

{}
```
