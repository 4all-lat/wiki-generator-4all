# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- [New feature description] (#PR_NUMBER)

### Changed
- [Change description] (#PR_NUMBER)

### Deprecated
- [What was deprecated and what to use instead] (#PR_NUMBER)

### Removed
- [What was removed] (#PR_NUMBER)

### Fixed
- [Bug fix description] (#PR_NUMBER)

### Security
- [Security fix description] (#PR_NUMBER)

## [VERSION] - YYYY-MM-DD

### Added
- [New feature] (#PR)

### Changed
- [Change] (#PR)

### Fixed
- [Bug fix] (#PR)

---

## Change Categories

| Category | When to use |
|----------|-------------|
| **Added** | New features for end users |
| **Changed** | Changes in existing functionality |
| **Deprecated** | Features that will be removed in future versions |
| **Removed** | Features that have been removed in this version |
| **Fixed** | Bug fixes |
| **Security** | Security-related fixes or changes |

## Conventional Commits Mapping

| Commit Type | Changelog Category |
|-------------|-------------------|
| `feat` | Added |
| `fix` | Fixed |
| `feat!` (breaking) | Changed / Removed |
| `perf` | Changed |
| `security` | Security |
| `docs`, `style`, `refactor`, `test`, `build`, `ci`, `chore` | (not in changelog) |

## PR Convention

- PR titles must follow Conventional Commits format.
- Every PR that changes user-facing behavior must update the `[Unreleased]` section.
- Include the PR number in parentheses: `(#NNN)`.
- On release, move `[Unreleased]` content to `[VERSION] - YYYY-MM-DD`.
