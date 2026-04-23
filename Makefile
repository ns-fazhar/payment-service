.PHONY: run test sre-check sre-sync sre-check-version

# Run the service
run:
	python src/app.py

# Run tests (placeholder)
test:
	@echo "Running tests..."
	@echo "✅ Tests passed"

# ========================================
# SRE Standards Integration - Top 5 Checks
# ========================================

# Run ALL Top 5 checks (recommended before opening PR)
sre-check-all:
	@echo "🔍 Running ALL SRE Top 5 checks..."
	@echo ""
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "1️⃣  SRE Checks (Reliability & Resilience)"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-sre-top5.sh | bash
	@echo ""
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "2️⃣  Operability Checks"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-operability-top5.sh | bash
	@echo ""
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "3️⃣  Observability Checks"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-observability-top5.sh | bash
	@echo ""
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown"); \
	if [ "$$CURRENT_BRANCH" != "main" ] && [ "$$CURRENT_BRANCH" != "master" ]; then \
		echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; \
		echo "4️⃣  NPI Checks (Feature Branch: $$CURRENT_BRANCH)"; \
		echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; \
		curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-npi-top5.sh | bash; \
	else \
		echo "ℹ️  NPI checks skipped (only run on feature branches)"; \
	fi

# Run individual check types
sre-check:
	@echo "🔧 Running SRE reliability checks..."
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-sre-top5.sh | bash

operability-check:
	@echo "⚙️  Running operability checks..."
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-operability-top5.sh | bash

observability-check:
	@echo "📊 Running observability checks..."
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-observability-top5.sh | bash

npi-check:
	@echo "🚀 Running NPI checks..."
	@CURRENT_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown"); \
	if [ "$$CURRENT_BRANCH" = "main" ] || [ "$$CURRENT_BRANCH" = "master" ]; then \
		echo "⚠️  NPI checks should run on feature branches, not $$CURRENT_BRANCH"; \
		echo "Create a feature branch first: git checkout -b feature/my-feature"; \
		exit 1; \
	fi
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-npi-top5.sh | bash

# Check if SRE standards version is current
sre-check-version:
	@echo "Checking SRE standards version..."
	@REMOTE_VERSION=$$(curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/VERSION 2>/dev/null || echo "unknown"); \
	LOCAL_VERSION=$$(cat .sre-version 2>/dev/null || echo "unknown"); \
	echo "Local version: $$LOCAL_VERSION"; \
	echo "Remote version: $$REMOTE_VERSION"; \
	if [ "$$REMOTE_VERSION" != "$$LOCAL_VERSION" ]; then \
		echo "⚠️  Version mismatch!"; \
		echo "Update .sre-version file or run: make sre-sync"; \
	else \
		echo "✅ Version up to date"; \
	fi

# Update .sre-version to latest
sre-sync:
	@echo "🔄 Syncing to latest SRE standards..."
	@REMOTE_VERSION=$$(curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/VERSION 2>/dev/null); \
	echo "$$REMOTE_VERSION" > .sre-version; \
	echo "✅ Updated to version $$REMOTE_VERSION"

# Install SRE skills for Claude (one-time setup)
sre-install-skills:
	@echo "📦 Installing SRE skills for Claude..."
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/install.sh | bash

# Help
help:
	@echo "Payment Service - Available Commands"
	@echo ""
	@echo "Service:"
	@echo "  make run                  Run the service locally"
	@echo "  make test                 Run tests"
	@echo ""
	@echo "SRE Top 5 Checks:"
	@echo "  make sre-check-all        🔍 Run ALL checks (recommended)"
	@echo "  make sre-check            🔧 Run SRE reliability checks"
	@echo "  make operability-check    ⚙️  Run operability checks"
	@echo "  make observability-check  📊 Run observability checks"
	@echo "  make npi-check            🚀 Run NPI checks (feature branches)"
	@echo ""
	@echo "SRE Management:"
	@echo "  make sre-check-version    Check if using latest SRE standards"
	@echo "  make sre-sync             Update to latest SRE standards version"
	@echo "  make sre-install-skills   Install Claude skills (one-time)"
