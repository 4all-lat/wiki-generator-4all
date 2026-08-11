# [SERVICE NAME]

> **Spoke Level — Section 00 (Home)**
> **Divio Category:** Tutorial
> **Primary Audience:** Dev (new joiners)

Last reviewed: YYYY-MM-DD

---

## Purpose

[1-2 sentence description of what this service does and why it exists.]

## Stack

| Component | Technology |
|-----------|------------|
| Language | [e.g., C# / TypeScript / Python] |
| Framework | [e.g., .NET 8 ASP.NET Core / Express / FastAPI] |
| Database | [e.g., PostgreSQL 16 / MongoDB 7] |
| Message Broker | [e.g., Kafka / RabbitMQ / N/A] |
| Cache | [e.g., Redis 7 / N/A] |
| Containerization | [e.g., Docker / Podman] |
| Orchestration | [e.g., Kubernetes / ECS / N/A] |

## Quickstart

### Prerequisites

- [Tool 1] (check: `[command]`)
- [Tool 2] (check: `[command]`)
- [Tool 3] (check: `[command]`)

### Steps

```bash
# 1. Clone the repository
git clone [REPO_URL]
cd [REPO_NAME]

# 2. Start dependencies (database, broker, etc.)
docker compose up -d

# 3. Run the service
[run command, e.g., dotnet run --project src/Service.API]

# 4. Verify it's running
curl http://localhost:[PORT]/health
# Expected: {"status": "healthy"}
```

### Access the API

- Swagger UI: http://localhost:[PORT]/swagger
- OpenAPI spec: http://localhost:[PORT]/swagger/v1/swagger.json

---

## Onboarding Tutorial (Divio Tutorial)

> This tutorial guides a new developer through making their first contribution.

### Step 1: Clone and Run

[Follow the Quickstart above. Verify the service is running and Swagger is accessible.]

### Step 2: Explore the Codebase

```
src/
  [Service].API/          # API layer (controllers, middleware, filters)
  [Service].Application/  # Business logic (services, DTOs, AutoMapper)
  [Service].Domain/       # Domain model (entities, interfaces)
  [Service].Infrastructure/ # Data access (repositories, DbContext, Kafka)
tests/
  [Service].Tests/        # Unit + integration tests
```

### Step 3: Make a Small Change

[Specific small change for the new developer to make — e.g., add a comment, rename a variable, add a log line.]

### Step 4: Run the Tests

```bash
[test command, e.g., dotnet test]
```

All tests should pass.

### Step 5: Open a Pull Request

```bash
git checkout -b tutorial/my-first-contribution
git add .
git commit -m "docs: add comment to [specific location]"
git push origin tutorial/my-first-contribution
```

Open a PR on GitHub. Tag your squad lead for review.

---

## Links

| Resource | Link |
|----------|------|
| Hub Service Catalog | [Link to Hub/02-Service-Catalog entry] |
| Architecture Docs | [Link to /docs/02-architecture/] |
| API Contract | [Link to /docs/03-technical/api-contract.md] |
| L1 Support Runbooks | [Link to /docs/07-l1-support/] |
| APM Dashboard | [Link to Grafana / Datadog] |
| CI/CD Pipeline | [Link to GitHub Actions / Azure DevOps] |
| On-call Schedule | [Link to PagerDuty] |
| Slack Channel | [#squad-channel] |

---

## Hub Reference

This Spoke follows the [Hub Official Templates](../../hub/03-official-templates/).
