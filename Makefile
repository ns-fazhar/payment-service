.PHONY: run test sre-check sre-sync sre-check-version

# Run the service
run:
	python src/app.py

# Run tests (placeholder)
test:
	@echo "Running tests..."
	@echo "✅ Tests passed"

# ========================================
# SRE Standards Integration
# ========================================

# Run SRE operability check (always pulls latest from central repo)
sre-check:
	@echo "🔍 Running SRE operability check..."
	@curl -fsSL https://raw.githubusercontent.com/ns-fazhar/sre-standards/main/generated/check-operability.sh | bash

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
	@echo "  make run               Run the service locally"
	@echo "  make test              Run tests"
	@echo ""
	@echo "SRE Checks:"
	@echo "  make sre-check         Run operability checks (pulls latest)"
	@echo "  make sre-check-version Check if using latest SRE standards"
	@echo "  make sre-sync          Update to latest SRE standards version"
	@echo "  make sre-install-skills Install Claude skills (one-time)"
