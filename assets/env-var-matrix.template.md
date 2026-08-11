# Environment Variable & Feature Flag Matrix — [SERVICE NAME]

> **Spoke Level — Section 03 (Technical) / 06 (L2 Operations)**
> **Divio Category:** Reference
> **Last reviewed:** YYYY-MM-DD

---

## Environment Variables

| Name | Description | Default | Impact of Change | Required | Env: Prod | Env: Staging | Env: Dev |
|------|-------------|---------|------------------|----------|-----------|-------------|----------|
| `DATABASE_URL` | Primary database connection string | — | Service cannot start without it | Yes | [Vault ref] | [Staging DB URL] | `localhost:5432/db` |
| `DATABASE_POOL_SIZE` | Max connections in the pool | `20` | Increasing improves throughput; decreasing saves resources | No | `30` | `20` | `10` |
| `DATABASE_POOL_TIMEOUT_MS` | Timeout for acquiring a connection | `30000` | Lowering fails faster under load; raising waits longer | No | `30000` | `30000` | `60000` |
| `REDIS_URL` | Redis cache connection string | `localhost:6379` | Cache disabled if unset; performance degrades | No | [Vault ref] | [Staging Redis URL] | `localhost:6379` |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka broker addresses (comma-separated) | `localhost:9092` | Service cannot process events without it | Yes | [Prod brokers] | [Staging brokers] | `localhost:9092` |
| `KAFKA_CONSUMER_GROUP` | Consumer group ID for this service | `[service]-group` | Changing it resets offset to latest; messages may be skipped | No | `[service]-group` | `[service]-group-staging` | `[service]-group-dev` |
| `JWT_SECRET` | Secret key for JWT signing | — | Changing it invalidates all existing tokens | Yes | [Vault ref] | [Staging secret] | `dev-secret-not-for-production` |
| `JWT_ISSUER` | JWT issuer claim | `[service]` | Must match what auth server sets | No | `[service]` | `[service]` | `[service]` |
| `JWT_AUDIENCE` | JWT audience claim | `[service]-api` | Must match what auth server sets | No | `[service]-api` | `[service]-api` | `[service]-api` |
| `JWT_EXPIRATION_MINUTES` | Token expiration time | `60` | Lowering improves security; raising improves UX | No | `60` | `60` | `1440` |
| `API_KEY_PREFIX` | Expected prefix for API keys | `sk_` | Changing it invalidates all existing API keys | No | `sk_` | `sk_` | `sk_` |
| `LOG_LEVEL` | Logging verbosity | `Information` | `Debug` increases volume; `Warning` reduces detail | No | `Warning` | `Information` | `Debug` |
| `LOG_FORMAT` | Log output format | `json` | `text` for local dev; `json` for production parsing | No | `json` | `json` | `text` |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window per IP | `100` | Lowering protects the service; raising allows more traffic | No | `100` | `500` | `10000` |
| `RATE_LIMIT_WINDOW_SECONDS` | Rate limit window duration | `60` | Adjust with `RATE_LIMIT_MAX_REQUESTS` | No | `60` | `60` | `10` |
| `CORS_ALLOWED_ORIGINS` | Comma-separated allowed origins | `*` | Production should be specific origins, not `*` | No | `https://app.example.com` | `https://staging.example.com` | `*` |
| `HEALTH_CHECK_INTERVAL_SECONDS` | Health check probe interval | `10` | Lowering detects failures faster; raising reduces noise | No | `10` | `10` | `30` |
| `SHUTDOWN_TIMEOUT_SECONDS` | Graceful shutdown timeout | `30` | Lowering kills in-flight requests faster; raising allows more to complete | No | `30` | `30` | `10` |

---

## Feature Flags

| Name | Description | Default | Impact of Enabling | Impact of Disabling | Env: Prod | Env: Staging | Env: Dev |
|------|-------------|---------|---------------------|---------------------|-----------|-------------|----------|
| `FEATURE_NEW_BILLING` | Enable new billing engine (v2) | `false` | Enables v2 billing logic; requires DB migration v3 | Falls back to v1 billing logic | `false` | `true` | `true` |
| `FEATURE_ORDER_CANCELLATION` | Enable order cancellation endpoint | `true` | `POST /api/v1/orders/{id}/cancel` becomes available | Endpoint returns 404 | `true` | `true` | `true` |
| `FEATURE_REAL_TIME_TRACKING` | Enable WebSocket order tracking | `false` | Enables `/ws/orders/{id}/tracking` endpoint | WebSocket endpoint disabled | `false` | `true` | `true` |
| `FEATURE_BULK_IMPORT` | Enable bulk order import via CSV | `false` | `POST /api/v1/orders/bulk` becomes available | Endpoint returns 404 | `false` | `false` | `true` |
| `FEATURE_AUDIT_LOGGING` | Enable detailed audit logging | `true` | All mutations are logged to audit table | Audit table not written to | `true` | `true` | `false` |

---

## Secret Variables

> These variables MUST NOT be stored in code or config files. Use Vault, K8s Secrets, or env vars injected at runtime.

| Name | Description | Storage | Rotation Policy |
|------|-------------|---------|-----------------|
| `DATABASE_URL` (password component) | Database password | Vault: `secret/[service]/db` | Every 90 days |
| `JWT_SECRET` | JWT signing key | Vault: `secret/[service]/jwt` | Every 90 days |
| `KAFKA_SASL_PASSWORD` | Kafka SASL password | Vault: `secret/[service]/kafka` | Every 90 days |
| `REDIS_PASSWORD` | Redis auth password | Vault: `secret/[service]/redis` | Every 180 days |

---

## Configuration Validation

The service validates its configuration on startup. If a required variable is missing, the service will fail to start with a clear error message:

```
[FATAL] Missing required environment variable: DATABASE_URL
```

If an optional variable is invalid (e.g., `DATABASE_POOL_SIZE=abc`), the service will log a warning and use the default value:

```
[WARN] Invalid value for DATABASE_POOL_SIZE: 'abc'. Using default: 20
```
