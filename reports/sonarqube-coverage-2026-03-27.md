# SonarQube Coverage Report - 2026-03-27

SonarQube base URL:
- http://localhost:9000

Summary:
- All 7 services have SonarQube `coverage` greater than 90%.
- All 7 services have SonarQube quality gate status `OK`.
- All 7 services have `bugs = 0`.
- All 7 services have `vulnerabilities = 0`.

| Service | Sonar Coverage | Line Coverage | Branch Coverage | Bugs | Vulnerabilities | Code Smells | Quality Gate |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| pharmacy-catalog | 95.8% | 98.1% | 63.3% | 0 | 0 | 25 | OK |
| pharmacy-admin | 96.0% | 97.7% | 71.9% | 0 | 0 | 28 | OK |
| pharmacy-auth | 96.1% | 97.9% | 75.0% | 0 | 0 | 18 | OK |
| pharmacy-config-server | 100.0% | 100.0% | n/a | 0 | 0 | 0 | OK |
| pharmacy-eureka | 100.0% | 100.0% | n/a | 0 | 0 | 0 | OK |
| pharmacy-gateway | 93.5% | 96.6% | 50.0% | 0 | 0 | 1 | OK |
| pharmacy-order | 90.2% | 94.8% | 57.0% | 0 | 0 | 47 | OK |

Important fixes completed in this pass:
- Raised catalog, admin, auth, config-server, eureka, gateway, and order coverage above 90%.
- Fixed H2 and Spring test configuration issues so all module test suites run cleanly.
- Removed Sonar bug issues in `CatalogService` by replacing the hashcode-to-userId conversion with `Integer.toUnsignedLong(...)`.
- Removed Sonar blocker resource-leak bugs in `pharmacy-admin` by converting JDBC `PreparedStatement` usage to try-with-resources.
- Added focused coverage tests for bootstrap classes, JWT utilities/filters, controllers, DTOs, entities, and service branches.

Verification commands used:
- `.\mvnw.cmd test`
- `.\mvnw.cmd verify sonar:sonar "-Dsonar.host.url=http://localhost:9000" "-Dsonar.login=..."`
