> **Note (2026-12-29):** This guide covers the legacy pattern-framework checks. For the current commit-time gap report (SRE Standards Report workflow, PR comment, central dashboard/API), see the top of [README.md](README.md).

# Payment Service - SRE Standards Demo Guide

## 🎯 Purpose

This service demonstrates how to integrate with centralized SRE standards for automated operability checks.

## 📊 Current Status

**SRE Standards Version**: 2.1.0
**Operability Status**: ❌ NOT PRODUCTION READY

**Issues Found**: 5 blocking, 5 warnings

## 🔍 Running Checks Locally

### Quick Check

```bash
make sre-check
```

This command:
1. Pulls the latest check script from central repo
2. Runs operability checks on your service
3. Shows results with file locations

### Example Output

```
🔍 SRE Operability Check (v2.1.0)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Checking readiness endpoint... ✗
  ❌ BLOCKING: Service must have /ready endpoint
     Fix: Add readiness endpoint that checks dependencies

Checking http timeouts... ✗
  ❌ BLOCKING: All HTTP calls must have timeout parameters
     Fix: Add timeout parameter to all HTTP calls

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

❌ CHECKS FAILED

Found 5 blocking issue(s) and 5 warning(s).
```

## 🛠️ Fixing the Issues

### Issue 1: Missing Readiness Endpoint

**Location**: Not implemented
**Severity**: 🔴 BLOCKING

**What's wrong**: No `/ready` endpoint for Kubernetes readiness probes.

**How to fix**:

```python
# Add to src/app.py

@app.route('/ready')
def readiness():
    """Check if service and dependencies are ready"""
    try:
        # Check database connection (if you have one)
        # db.execute("SELECT 1")

        # Check external dependencies
        response = requests.get(
            'https://payment-gateway.example.com/health',
            timeout=5
        )
        response.raise_for_status()

        return jsonify({
            "status": "ready",
            "dependencies": {"payment_gateway": "ok"}
        }), 200

    except Exception as e:
        logger.error(f"Readiness check failed: {e}")
        return jsonify({
            "status": "not ready",
            "error": str(e)
        }), 503
```

**Why it matters**: Kubernetes needs this to know when your service is ready to receive traffic.

---

### Issue 2: HTTP Calls Without Timeout

**Location**: `src/app.py:33` and `src/app.py:47`
**Severity**: 🔴 BLOCKING

**What's wrong**:

```python
# ❌ BAD - Can hang forever
response = requests.post(
    'https://payment-gateway.example.com/process',
    json=data
)
```

**How to fix**:

```python
# ✅ GOOD - Has timeout
response = requests.post(
    'https://payment-gateway.example.com/process',
    json=data,
    timeout=30  # Will timeout after 30 seconds
)

# ✅ BETTER - Separate connect and read timeouts
response = requests.post(
    'https://payment-gateway.example.com/process',
    json=data,
    timeout=(5, 30)  # (connect timeout, read timeout)
)
```

**Apply to both locations**:
- Line 33 in `process_payment()`
- Line 47 in `get_payment()`

**Why it matters**: Without timeouts, your service can hang indefinitely if the external API is slow, causing cascading failures.

---

### Issue 3: No Circuit Breaker

**Location**: External service calls not protected
**Severity**: 🔴 BLOCKING

**What's wrong**: Calls to payment gateway have no circuit breaker protection.

**How to fix**:

```python
# 1. Install pybreaker
# Add to requirements.txt:
# pybreaker==1.0.1

# 2. Add to src/app.py:
from pybreaker import CircuitBreaker

# Configure circuit breaker
payment_breaker = CircuitBreaker(
    fail_max=5,           # Open after 5 consecutive failures
    timeout_duration=60,  # Wait 60 seconds before trying again
    name="payment_gateway"
)

# 3. Wrap the external call:
@payment_breaker
def call_payment_gateway(url, data):
    """Protected call to payment gateway"""
    response = requests.post(url, json=data, timeout=30)
    response.raise_for_status()
    return response.json()

# 4. Use in your endpoint:
@app.route('/api/payment', methods=['POST'])
def process_payment():
    data = request.get_json()

    try:
        result = call_payment_gateway(
            'https://payment-gateway.example.com/process',
            data
        )
        return jsonify(result), 200
    except CircuitBreakerError:
        logger.warning("Payment gateway circuit breaker open")
        return jsonify({
            "error": "Payment service temporarily unavailable"
        }), 503
    except Exception as e:
        logger.error(f"Payment failed: {str(e)}")
        return jsonify({"error": "Payment processing failed"}), 500
```

**Why it matters**: Prevents repeated calls to a failing service, allowing it time to recover and protecting your service from cascading failures.

---

### Issue 4: Hardcoded Secrets

**Location**: `src/app.py` (payment gateway URL)
**Severity**: 🔴 BLOCKING

**What's wrong**: External URLs and potentially secrets hardcoded in code.

**How to fix**:

```python
# 1. Use environment variables
import os

PAYMENT_GATEWAY_URL = os.environ.get(
    'PAYMENT_GATEWAY_URL',
    'https://payment-gateway.example.com'
)

# 2. Update calls to use variable
response = requests.post(
    f'{PAYMENT_GATEWAY_URL}/process',
    json=data,
    timeout=30
)

# 3. Create .env file (don't commit!)
# PAYMENT_GATEWAY_URL=https://payment-gateway.example.com
# API_KEY=your-secret-key

# 4. Load in app
from dotenv import load_dotenv
load_dotenv()
```

**Why it matters**: Hardcoded secrets in source code are a security risk.

---

### Issue 5: No Runbook

**Location**: Missing `RUNBOOK.md`
**Severity**: 🔴 BLOCKING

**What's wrong**: No operational documentation for on-call engineers.

**How to fix**: Create `RUNBOOK.md`:

```markdown
# Payment Service Runbook

## Service Overview
- **Purpose**: Process payments via external gateway
- **Owner**: Engineering Team
- **On-call**: #payment-oncall Slack channel

## Architecture
```
User → Payment Service → Payment Gateway API
```

## Common Issues

### 1. High Latency
**Symptoms**: Requests taking > 5 seconds

**Check**:
- Payment gateway health: `curl https://payment-gateway.example.com/health`
- Our metrics: `http://localhost:5000/metrics`

**Actions**:
1. Check if circuit breaker is open (logs will show)
2. Verify payment gateway status page
3. Scale up replicas: `kubectl scale deployment payment-service --replicas=5`

**Escalation**: If gateway is down, contact payment gateway team (#payment-gateway)

### 2. 500 Errors
**Symptoms**: Errors in `/api/payment` endpoint

**Check**:
- Logs: `kubectl logs -l app=payment-service --tail=100`
- Look for timeout errors or connection failures

**Actions**:
1. Check readiness: `curl http://localhost:5000/ready`
2. Verify external dependency health
3. Check circuit breaker status in logs

**Escalation**: Page backend team if internal service issue

### 3. Circuit Breaker Open
**Symptoms**: "Payment service temporarily unavailable" errors

**Check**:
- Logs will show: "Circuit breaker open"
- Payment gateway status

**Actions**:
1. Wait 60 seconds for automatic retry
2. If issue persists, check payment gateway
3. Consider increasing circuit breaker timeout if gateway is slow but functional

## Dashboards
- Grafana: `https://grafana.company.com/d/payment-service`
- Metrics: `http://payment-service:5000/metrics`

## Alerts
- **High Error Rate**: Page on-call
- **Circuit Breaker Open**: Warning to #payments channel
- **High Latency**: Page on-call if > 5s for 5 minutes

## Dependencies
- Payment Gateway API (external)
- Redis (cache) - future
- PostgreSQL (database) - future

## Configuration
- Environment: `PAYMENT_GATEWAY_URL`
- Timeout: 30 seconds
- Circuit breaker: Fails open after 5 failures, retries after 60s
```

**Why it matters**: On-call engineers need to know how to respond to incidents quickly.

---

## 📈 After Fixing

Once you fix all issues, re-run checks:

```bash
make sre-check
```

Expected output:

```
🔍 SRE Operability Check (v2.1.0)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Checking readiness endpoint... ✓
Checking health endpoint... ✓
Checking metrics endpoint... ⚠
Checking structured logging... ⚠
Checking http timeouts... ✓
Checking circuit breaker... ✓
Checking error handling... ⚠
Checking dockerfile... ⚠
Checking kubernetes manifests... ⚠
Checking dependency management... ✓
Checking no hardcoded secrets... ✓
Checking readme... ✓
Checking runbook... ✓

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⚠️  PASSED WITH WARNINGS

Found 0 blocking issue(s) and 5 warning(s).
```

**Status**: ✅ READY FOR PRODUCTION (warnings are non-blocking)

---

## 🚀 GitHub Actions Integration

This service is already configured! Every PR automatically runs SRE checks.

**What happens**:
1. You create a PR
2. GitHub Actions runs `.github/workflows/sre-checks.yml`
3. Workflow calls central `sre-standards` repo
4. Bot posts comment with results
5. You fix issues and push again
6. Checks re-run automatically

**No maintenance needed** - workflow always uses latest checks from central repo.

---

## 🎓 Learning More

### Interactive Development with Claude

For deeper analysis:

```bash
# Install Claude skills (one-time)
make sre-install-skills

# Then use Claude
cd payment-service
claude code
> /operability-check

# Claude will:
# - Analyze your code deeply
# - Explain each issue
# - Provide context-aware fixes
# - Answer follow-up questions
```

### Understanding SRE Standards

See the central repo:
- `../sre-standards/README.md` - Overview
- `../sre-standards/mappings/check-patterns.yaml` - All check definitions

### Checking Your Version

```bash
# See what version you're using
cat .sre-version

# See latest version
make sre-check-version

# Update to latest
make sre-sync
```

---

## ✅ Checklist for Production

Before deploying:

- [ ] Fix all blocking issues (run `make sre-check`)
- [ ] Add `/ready` endpoint
- [ ] Add timeouts to all HTTP calls
- [ ] Implement circuit breaker
- [ ] Remove hardcoded secrets (use env vars)
- [ ] Create RUNBOOK.md
- [ ] Add Dockerfile (recommended)
- [ ] Add K8s manifests (recommended)
- [ ] Add `/metrics` endpoint (recommended)
- [ ] Use structured logging (recommended)

---

**Questions?** Check the [central sre-standards repo](../sre-standards/README.md)
