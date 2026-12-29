# Payment Service

A sample payment processing microservice demonstrating SRE checks integration.

## Overview

This service:
- Processes payments via external gateway
- Demonstrates SRE standards integration
- Contains intentional issues for demo purposes

## SRE Standards Integration

This service uses the central [sre-standards](https://github.com/ns-fazhar/sre-standards) repository for automated checks.

### SRE Standards Report (PR CI — recommended)

Every PR runs the central reusable report workflow (`.github/workflows/sre-standards-report.yml`, one-line `uses:` reference to `sre-standards@main` — zero-sync, no secrets):

- 29 repo checks + 3 diff checks against the SRE Standards (advisory, non-blocking)
- **PR comment** with the gap report: score, severity, standard, evidence (`file:line`)
- uploads a `sre-standards-report` artifact, which the central collector pulls for reporting:
  - Dashboard: <https://ns-fazhar.github.io/sre-standards/>
  - API: <https://ns-fazhar.github.io/sre-standards/api/reports.json>

### Legacy: SRE Checks (GitHub Actions)

Every PR automatically runs SRE operability checks:
- ✅ Checks run on every PR
- 💬 Results posted as PR comment
- 📊 Shows exactly what needs fixing
- 🔄 Always uses latest checks from central repo

**No maintenance required** - workflow references central repo.

### Local Development

Run checks before committing:

```bash
# Quick check (30 seconds)
make sre-check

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

**Version**: 2.1.0
**Status**: ❌ NOT PRODUCTION READY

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

This service follows [sre-standards](https://github.com/ns-fazhar/sre-standards) v2.1.0.

For SRE teams: All checks are defined in the central repo. Update once, all services get it.

---

**Maintained by**: Engineering Team
**SRE Standards**: v2.1.0
