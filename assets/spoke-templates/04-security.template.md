# Security — [SERVICE NAME]

> **Spoke Level — Section 04 (Security)**
> **Divio Category:** Reference
> **Primary Audience:** Dev, L2 Operations, Security

Last reviewed: YYYY-MM-DD

---

## 1. RBAC Matrix

### Roles

| Role | Description |
|------|-------------|
| `Admin` | Full access to all endpoints and operations |
| `Operator` | Read access + operational endpoints (health, metrics) |
| `User` | Read access to own data only |
| `Service` | Service-to-service access (API Key auth) |

### Permission Matrix

| Endpoint / Resource | Admin | Operator | User | Service |
|---------------------|-------|----------|------|---------|
| `GET /api/v1/[resource]` | All | All | Own only | All |
| `POST /api/v1/[resource]` | Yes | No | No | Yes |
| `PUT /api/v1/[resource]/{id}` | Yes | No | Own only | No |
| `DELETE /api/v1/[resource]/{id}` | Yes | No | No | No |
| `GET /health` | Yes | Yes | Yes | Yes |
| `GET /metrics` | Yes | Yes | No | No |

---

## 2. Secrets Management

### Where Secrets Live

| Secret | Storage | Rotation Policy | Access |
|--------|---------|-----------------|--------|
| Database password | [Vault / K8s Secret / Env Var] | Every [90] days | [Who/what can access] |
| JWT signing key | [Vault / K8s Secret / Env Var] | Every [90] days | [Who/what can access] |
| API keys | [Vault / K8s Secret / Env Var] | Every [180] days | [Who/what can access] |
| Kafka SASL credentials | [Vault / K8s Secret / Env Var] | Every [90] days | [Who/what can access] |

### Rotation Procedure

[Step-by-step procedure for rotating each secret. Include who performs the rotation, what commands to run, and how to verify.]

```bash
# Example: Rotate database password
# 1. Generate new password
NEW_PASSWORD=$(openssl rand -base64 32)

# 2. Update in vault
vault kv put secret/service-name/db password="$NEW_PASSWORD"

# 3. Restart service to pick up new secret
kubectl rollout restart deployment/service-name

# 4. Verify
kubectl logs -l app=service-name --tail=20
```

### No Secrets in Git

- `appsettings.Production.json` must NOT contain real credentials.
- Use environment variables or vault integration.
- Pre-commit hooks should scan for secrets (e.g., [gitleaks / trufflehog]).

---

## 3. Compliance

### Applicable Standards

| Standard | Applicable? | How This Service Complies |
|----------|-------------|---------------------------|
| GDPR | [Yes/No] | [How: PII encryption, right-to-be-forgotten procedure] |
| SOC 2 | [Yes/No] | [How: audit logs, access controls] |
| PCI-DSS | [Yes/No] | [How: no card data stored, tokenization] |
| HIPAA | [Yes/No] | [How: N/A or specific measures] |

### PII Handling

| PII Field | Storage | Encryption | Masking in Logs | Retention |
|-----------|---------|------------|-----------------|-----------|
| [Field 1] | [DB / Vault] | [AES-256 / TLS] | [Yes: ***-**-1234] | [7 years] |
| [Field 2] | [DB / Vault] | [AES-256 / TLS] | [Yes: ***@***.com] | [7 years] |

### Right to be Forgotten (GDPR)

[Procedure for deleting a user's data upon request. Include which tables to purge, which backups to consider, and verification steps.]

---

## 4. Threat Model

### Attack Surface

| Surface | Threat | Mitigation |
|---------|--------|------------|
| Public API | SQL injection | Parameterized queries, input validation |
| Public API | XSS | JSON-only responses, no HTML rendering |
| Public API | Brute force auth | Rate limiting on auth endpoints |
| Public API | DDoS | Rate limiting, WAF, CDN |
| Internal network | Eavesdropping | TLS for all internal communication |
| Secrets | Leakage | Vault storage, no secrets in Git, pre-commit hooks |

### STRIDE Analysis (optional)

| Threat (STRIDE) | Category | Mitigation |
|-----------------|----------|------------|
| [Spoofing] | Authentication | JWT validation, API Key auth |
| [Tampering] | Integrity | TLS, signed tokens |
| [Repudiation] | Non-repudiation | Audit logs with correlation IDs |
| [Information Disclosure] | Confidentiality | RBAC, tenant isolation, no stack traces |
| [Denial of Service] | Availability | Rate limiting, auto-scaling |
| [Elevation of Privilege] | Authorization | RBAC, least privilege principle |
