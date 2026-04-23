# Payment Service

A sample payment processing microservice demonstrating SRE checks integration.

## Overview

This service:
- Processes payments via external gateway
- Demonstrates SRE standards integration
- Contains intentional issues for demo purposes

## SRE Standards Integration

This service uses the central [sre-standards](https://github.com/ns-fazhar/sre-standards) repository for automated checks.

### Automated Checks (GitHub Actions)

Every PR automatically runs **3 types of checks**:

1. **🔧 SRE Checks (Reliability & Resilience)** - All PRs, entire codebase
   - HTTP timeouts, circuit breakers, resource leaks, retries, health endpoints

2. **⚙️ Operability** - All PRs, entire codebase
   - No hardcoded secrets, graceful shutdown, Dockerfile, config validation

3. **📊 Observability** - All PRs, entire codebase  
   - Prometheus metrics, SUMO logging, duration tracking, request IDs

**On-Demand Check:**

4. **🚀 NPI (New Product Introduction)** - Run manually on feature branches
   - SQL injection, feature flags, migrations, breaking changes, test coverage
   - Run via: `make npi-check` or GitHub Actions UI

**Benefits:**
- ✅ 3 parallel checks on every PR
- 💬 Results posted as PR comments
- 📊 Shows exactly what needs fixing
- 🔄 Always uses latest checks from central repo
- 🎯 NPI validates new code on-demand

**No maintenance required** - workflow references `sre-standards@main`.

### Local Development

Run checks before committing:

```bash
# Run ALL Top 5 checks (recommended)
make sre-check-all

# Or run individually:
make sre-check            # SRE reliability
make operability-check    # Operability  
make observability-check  # Observability
make npi-check            # NPI (feature branches only)

# Check your version
make sre-check-version

# Update to latest standards
make sre-sync
```

### Interactive Development with Claude

For deep analysis and guidance:

```bash
# One-time install
make sre-install-skills

# Then use Claude Code
cd payment-service
claude code
> /operability-check
```

## Current SRE Status

**Version**: 4.0.0 (Top 5 Patterns)
**Status**: ❌ NOT PRODUCTION READY (Demo service with intentional issues)

### Known Issues (Intentional for Demo)

1. **❌ BLOCKING**: No timeout on HTTP calls
   - Location: `src/app.py:33` and `src/app.py:47`
   - Fix: Add `timeout=30` parameter

2. **❌ BLOCKING**: No circuit breaker pattern
   - Fix: Install `pybreaker` and wrap external calls

3. **❌ BLOCKING**: No `/ready` endpoint
   - Fix: Add readiness endpoint that checks dependencies

4. **⚠️ WARNING**: No `/metrics` endpoint
   - Fix: Install `prometheus-flask-exporter`

5. **❌ BLOCKING**: No runbook documentation
   - Fix: Create `RUNBOOK.md`

## Quick Start

### Run Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Run service
make run

# Or
python src/app.py
```

### Run SRE Checks

```bash
# Run checks
make sre-check

# Expected output: Failures (this is intentional)
# Follow instructions to fix issues
```

## Fixing the Issues

See [DEMO-GUIDE.md](./DEMO-GUIDE.md) for step-by-step fix instructions.

## API Endpoints

- `GET /health` - Health check
- `GET /ready` - Readiness check (❌ TODO: Not implemented)
- `POST /api/payment` - Process payment
- `GET /api/payment/<id>` - Get payment status
- `GET /api/user/<id>` - Get user details

## Architecture

```
Payment Service
    │
    ├─ POST /api/payment
    │   └──> External Payment Gateway (no timeout! ❌)
    │
    └─ GET /api/payment/<id>
        └──> External Payment Gateway (no timeout! ❌)
```

## Development Workflow

```bash
# 1. Make changes
vim src/app.py

# 2. Run checks locally
make sre-check

# 3. Fix issues if any
# ... make fixes ...

# 4. Commit
git add .
git commit -m "Add payment endpoint"

# 5. Push and create PR
git push
# GitHub Actions automatically runs checks
# Bot comments on PR with results
```

## SRE Standards

This service follows [sre-standards](https://github.com/ns-fazhar/sre-standards) v4.0.0 (Top 5 Patterns).

**For SRE teams**: All checks are defined in the central repo. Update once, all services get it automatically via `@main` reference.

**For developers**: Just commit and push - GitHub Actions runs all 4 check types automatically!

---

**Maintained by**: Engineering Team
**SRE Standards**: v4.0.0 (Top 5 Patterns)
**Stack**: Prometheus (metrics) + SUMO Logic (logging)
