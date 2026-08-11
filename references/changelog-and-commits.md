# Keep a Changelog & Conventional Commits — Deep Dive

This document covers the Keep a Changelog format, Conventional Commits specification, and how to map PRs to changelog entries for release traceability.

## Keep a Changelog

[Keep a Changelog](https://keepachangelog.com/) is a format for maintaining a human-readable changelog file. It is organized by version and categorized by change type.

### Format

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- New endpoint `GET /api/v1/orders/{id}/tracking` for real-time order tracking (#142)

### Changed
- `GET /api/v1/orders` now returns `shipmentId` field in responses (#138)

### Fixed
- Pagination offset bug on `GET /api/v1/orders?page=1` (#145)

## [1.2.0] - 2026-08-01

### Added
- Feature flag support via `FEATURE_*` environment variables (#120)
- New endpoint `POST /api/v1/orders/{id}/cancel` for order cancellation (#125)

### Changed
- Upgraded to .NET 8.0.2 (#130)
- Rate limiting defaults changed from 100/60s to 200/60s (#132)

### Deprecated
- `GET /api/v1/orders/all` is deprecated. Use `GET /api/v1/orders?page=1&pageSize=100` instead (#127)

### Fixed
- Race condition in order creation when two concurrent requests use the same SKU (#135)

### Security
- Fixed JWT validation bypass when `alg=none` is sent in the token header (#140)

## [1.1.0] - 2026-07-01

### Added
- Initial release of the Order Service
- Endpoints: `GET /api/v1/orders`, `GET /api/v1/orders/{id}`, `POST /api/v1/orders`
- PostgreSQL persistence with EF Core
- Kafka event publishing for `OrderCreated` and `OrderCancelled`

## [1.0.0] - 2026-06-15

### Added
- Project scaffold and initial architecture
```

### Change Categories

| Category | When to use |
|----------|-------------|
| **Added** | New features for end users |
| **Changed** | Changes in existing functionality |
| **Deprecated** | Features that will be removed in future versions |
| **Removed** | Features that have been removed in this version |
| **Fixed** | Bug fixes |
| **Security** | Security-related fixes or changes |

### Rules

1. **Always have an `[Unreleased]` section** at the top for ongoing changes.
2. **On release,** move `[Unreleased]` content to a new `[VERSION] - YYYY-MM-DD` section.
3. **Link versions** to the corresponding Git tag or release page.
4. **Use Semantic Versioning:** `MAJOR.MINOR.PATCH`
   - MAJOR: Breaking changes
   - MINOR: New features (backward-compatible)
   - PATCH: Bug fixes (backward-compatible)
5. **Every entry should be human-readable** — not a raw git log dump.
6. **Include PR numbers** in parentheses for traceability.

---

## Conventional Commits

[Conventional Commits](https://www.conventionalcommits.org/) is a specification for structuring commit messages. It provides a standard format that makes it easy to generate changelogs automatically.

### Commit Message Format

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

### Commit Types

| Type | Maps to Changelog Category | Description |
|------|-----------------------------|-------------|
| `feat` | Added | A new feature |
| `fix` | Fixed | A bug fix |
| `docs` | (not in changelog) | Documentation only changes |
| `style` | (not in changelog) | Code style changes (formatting, etc.) |
| `refactor` | (not in changelog) | Code refactoring without behavior change |
| `perf` | Changed | Performance improvement |
| `test` | (not in changelog) | Adding or correcting tests |
| `build` | (not in changelog) | Build system or dependency changes |
| `ci` | (not in changelog) | CI configuration changes |
| `chore` | (not in changelog) | Other routine tasks |

### Breaking Changes

Breaking changes are indicated by:
- A `!` after the type/scope: `feat!: remove deprecated endpoint`
- Or a `BREAKING CHANGE:` footer

Breaking changes map to a MAJOR version bump in Semantic Versioning.

### Examples

```
feat(orders): add order tracking endpoint

Add GET /api/v1/orders/{id}/tracking for real-time order tracking.
Returns the current shipment status and estimated delivery date.

Closes #142
```

```
fix(orders): correct pagination offset on page 1

The offset calculation was `page ?? (1-1) * pageSize` which evaluated
to `page ?? 0 * pageSize` = `0` instead of `(page-1) * pageSize`.
Fixed by adding parentheses: `((page ?? 1) - 1) * pageSize`.

Fixes #145
```

```
feat(auth)!: change JWT validation to reject alg=none

BREAKING CHANGE: JWT tokens with `alg=none` in the header are now
rejected. Any client sending such tokens will receive 401.

Closes #140
```

```
docs: update L1 runbook for DLQ purge

Add step-by-step commands for purging the dead letter queue.
```

---

## PR-to-Changelog Mapping

### Workflow

1. **Developer opens a PR** with a Conventional Commits title.
2. **Developer adds a changelog entry** under `[Unreleased]` in `CHANGELOG.md`.
3. **PR is reviewed and merged.**
4. **On release,** the `[Unreleased]` section becomes `[VERSION] - YYYY-MM-DD`.

### Mapping Table

| Commit Type | Changelog Category | Example Commit | Example Changelog Entry |
|-------------|-------------------|----------------|------------------------|
| `feat` | Added | `feat: add order tracking endpoint` | `New endpoint for order tracking (#142)` |
| `fix` | Fixed | `fix: correct pagination offset` | `Pagination offset bug on page 1 fixed (#145)` |
| `feat!` | Changed / Removed | `feat!: remove deprecated endpoint` | `Removed deprecated GET /api/v1/orders/all (#150)` |
| `perf` | Changed | `perf: optimize order query index` | `Order query performance improved with composite index (#148)` |
| `security` (custom) | Security | `security: fix JWT alg=none bypass` | `JWT validation bypass fixed (#140)` |

### PR Title Convention

PR titles must follow Conventional Commits format. This allows automated tools to generate changelog entries from merged PRs.

**Good PR titles:**
- `feat(orders): add order cancellation endpoint`
- `fix(pagination): correct offset calculation on page 1`
- `docs(l1-support): add DLQ purge runbook`

**Bad PR titles:**
- `Update stuff`
- `Fix bug`
- `Various changes`
- `WIP`

---

## Automated Changelog Generation

### Tools

| Tool | Stack | How it works |
|------|-------|--------------|
| [semantic-release](https://github.com/semantic-release/semantic-release) | Node.js | Reads Conventional Commits, auto-generates changelog, auto-versions |
| [standard-version](https://github.com/conventional-changelog/standard-version) | Node.js | Generates changelog from commits, bumps version |
| [GitVersion](https://gitversion.net/) | .NET | Semantic versioning based on Git history |
| [release-please](https://github.com/googleapis/release-please) | Multi | GitHub Action that creates release PRs from Conventional Commits |
| [conventional-changelog](https://github.com/conventional-changelog/conventional-changelog) | Multi | Core library for generating changelogs from commits |

### GitHub Actions Example

```yaml
name: Release

on:
  push:
    branches: [main]

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Create Release
        uses: google-github-actions/release-please-action@v4
        with:
          release-type: simple
          # This will:
          # 1. Read Conventional Commits since last release
          # 2. Create a release PR that updates CHANGELOG.md and version
          # 3. When the PR is merged, create a GitHub Release with tags
```

---

## Common Pitfalls

| Pitfall | Why it's bad | What to do instead |
|---------|-------------|-------------------|
| Changelog is a git log dump | Not useful for humans | Curate entries with human-readable descriptions |
| No `[Unreleased]` section | Ongoing changes have nowhere to go | Always keep `[Unreleased]` at the top |
| PR titles don't follow Conventional Commits | Can't auto-generate changelog | Enforce PR title format with a linter |
| Breaking changes not marked | Consumers don't know to expect breaking changes | Use `!` or `BREAKING CHANGE:` footer |
| Changelog entries without PR numbers | No traceability to the code change | Always include `(#NNN)` in entries |
| Versions not linked to tags | Hard to find the code at a specific version | Link `[1.2.0]` to the Git tag URL |
| Multiple changes in one commit | Hard to categorize | One logical change per commit |
| `chore` commits in changelog | Noise in the changelog | Only `feat`, `fix`, `perf`, and breaking changes go in the changelog |
