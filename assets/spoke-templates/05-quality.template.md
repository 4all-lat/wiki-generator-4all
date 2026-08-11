# Quality — [SERVICE NAME]

> **Spoke Level — Section 05 (Quality)**
> **Divio Category:** How-To Guide
> **Primary Audience:** Dev, QA

Last reviewed: YYYY-MM-DD

---

## 1. Test Strategy

### Test Pyramid

```
        /\
       /  \        E2E (10%)
      /----\
     /      \      Integration (20%)
    /--------\
   /          \    Unit (70%)
  /____________\
```

### Unit Tests

| What | Framework | Mocking | Coverage Target |
|------|-----------|---------|-----------------|
| Controllers | [xUnit / Vitest / pytest] | [Moq / built-in / unittest.mock] | >= 80% |
| Services | [Framework] | [Mocking lib] | >= 80% |
| Repositories | [Framework] | [Mocking lib] | >= 80% |
| Middleware | [Framework] | [Mocking lib] | >= 80% |

### Integration Tests

| What | Framework | Type | Speed |
|------|-----------|------|-------|
| API routing + auth | [WebApplicationFactory / Supertest / httpx] | In-memory | ~2s |
| DB queries + tenant isolation | [Playwright / HttpClient / httpx] | Live | ~55s |
| Event publishing + consumption | [Framework] | Live | ~30s |

### E2E Tests

| What | Framework | When to Run |
|------|-----------|-------------|
| Critical user journeys | [Playwright / Selenium] | Nightly / pre-release |

---

## 2. Coverage Goals

| Module Type | Line Coverage Target | Branch Coverage Target |
|-------------|---------------------|------------------------|
| Controllers | >= 80% | >= 70% |
| Services | >= 80% | >= 70% |
| Repositories | >= 80% | >= 70% |
| Domain / Entities | >= 90% | >= 80% |
| Middleware / Filters | >= 80% | >= 70% |
| Migrations | Excluded | Excluded |
| Configuration | Excluded | Excluded |

### Coverage Enforcement

- CI build fails if coverage drops below threshold.
- Coverage report generated on every PR.
- Tool: [Coverlet / c8 / coverage.py]

---

## 3. Static Analysis

| Tool | Purpose | Config File | CI Gate |
|------|---------|-------------|---------|
| [SonarQube / ESLint / Ruff] | Code quality + code smells | [Config path] | Yes — must pass |
| [Snyk / Dependabot / Trivy] | Dependency vulnerabilities | [Config path] | Yes — no high CVEs |
| [Roslyn analyzers / TSLint] | Language-specific rules | [Config path] | Yes — must pass |
| [gitleaks / trufflehog] | Secret scanning | [Config path] | Yes — no secrets |

---

## 4. CI Quality Gates

The following must pass before a PR can be merged:

- [ ] All unit tests pass
- [ ] All integration tests pass (in-memory tier)
- [ ] Line coverage >= 80%
- [ ] Static analysis passes (no new warnings)
- [ ] No dependency vulnerabilities (high or critical)
- [ ] No secrets detected in code
- [ ] Build succeeds in CI environment
- [ ] CHANGELOG.md updated (if user-facing change)
- [ ] At least one code review approval

### Pre-Release (Full Suite)

Before every release, additionally:

- [ ] All E2E tests pass
- [ ] Security tests pass (OWASP API Top 10)
- [ ] Performance tests meet P95 latency target
- [ ] Mutation score >= 60%
- [ ] Smoke tests pass against staging environment

---

## 5. Test Categorization

| Category | Trait / Marker | When to Run | Duration |
|----------|---------------|-------------|----------|
| Smoke | `[Trait("Category", "Smoke")]` / `@smoke` | Every commit | ~30s |
| Regression | `[Trait("Category", "Regression")]` / `@regression` | Every PR | ~5min |
| Security | `[Trait("Category", "Security")]` / `@security` | Nightly / pre-release | ~5min |
| Performance | `[Trait("Category", "Performance")]` / `@performance` | Nightly / pre-release | ~10min |
| Full | (all) | Nightly / pre-release | ~15min |

> See the `quality-assurance-4all` skill for detailed test stratification.
