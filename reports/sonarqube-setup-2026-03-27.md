# SonarQube Setup

Date: 2026-03-27

## Access

- SonarQube UI: `http://localhost:9000`
- Status API: `http://localhost:9000/api/system/status`
- Login username: `admin`
- Login password: `admin`

## Docker Services

- `sonarqube-db`
- `sonarqube`

## Project Integration

- JaCoCo and Sonar Maven plugins are present across all Java services.
- Root Sonar properties now point at the actual module source, test, and binary directories.
- Helper script added:
  [run-sonarqube-analysis.ps1](/C:/Users/ASUS/Desktop/Online%20Pharmacy%20and%20Medicine%20Deliveryy/tools/run-sonarqube-analysis.ps1)

## Run Analysis

1. Open SonarQube at `http://localhost:9000`
2. Log in with `admin` / `admin`
3. Create a user token
4. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\run-sonarqube-analysis.ps1 -SonarToken "<your-token>"
```

If you only want to populate Sonar dashboards quickly without running tests:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\run-sonarqube-analysis.ps1 -SonarToken "<your-token>" -SkipTests
```

## Live Dashboards

- Catalog: `http://localhost:9000/dashboard?id=pharmacy-catalog`
- Admin: `http://localhost:9000/dashboard?id=pharmacy-admin`
- Auth: `http://localhost:9000/dashboard?id=pharmacy-auth`
- Config Server: `http://localhost:9000/dashboard?id=pharmacy-config-server`
- Eureka: `http://localhost:9000/dashboard?id=pharmacy-eureka`
- Gateway: `http://localhost:9000/dashboard?id=pharmacy-gateway`
- Order: `http://localhost:9000/dashboard?id=pharmacy-order`

## Notes

- SonarQube server status was verified as `UP`.
- The helper script publishes each service as its own SonarQube project so you can inspect them separately.
- A `-SkipTests` bootstrap scan was run successfully and all 7 projects are visible in SonarQube.
- A full test-backed scan still exposes existing H2/data.sql issues in `CatalogService` and `pharmacy-order`, so coverage reporting for those modules should be fixed before relying on quality gate coverage numbers.
