# AgentOps AI Platform - Makefile
# Run the entire platform with: make dev

.PHONY: dev backend frontend install install-backend install-frontend clean kill check help
.PHONY: lint format test build prod venv upgrade-deps logs security-check pre-push

# Python configuration
PYTHON := python3
PIP := pip3
VENV := venv
VENV_BIN := $(VENV)/bin

# Default target - show help
help:
	@echo "╔════════════════════════════════════════════════════════════════╗"
	@echo "║          AgentOps AI Platform - Available Commands            ║"
	@echo "╚════════════════════════════════════════════════════════════════╝"
	@echo ""
	@echo "🚀 Development:"
	@echo "  make dev              - Start both backend and frontend (localhost)"
	@echo "  make backend          - Start only the backend (port 8000)"
	@echo "  make frontend         - Start only the frontend (port 3000)"
	@echo "  make logs             - View backend logs (if running in background)"
	@echo ""
	@echo "📦 Installation:"
	@echo "  make install          - Install all dependencies"
	@echo "  make install-backend  - Install Python dependencies"
	@echo "  make install-frontend - Install Node.js dependencies"
	@echo "  make venv             - Create Python virtual environment"
	@echo "  make upgrade-deps     - Upgrade all dependencies to latest"
	@echo ""
	@echo "🔍 Quality & Testing:"
	@echo "  make check            - Verify API keys and dependencies"
	@echo "  make lint             - Run linters (Python + TypeScript)"
	@echo "  make format           - Auto-format code (Python + TypeScript)"
	@echo "  make test             - Run all tests"
	@echo "  make security-check   - Scan for secrets before pushing"
	@echo "  make pre-push         - Full check before git push (format + lint + security)"
	@echo ""
	@echo "🏗️  Build & Production:"
	@echo "  make build            - Build frontend for production"
	@echo "  make prod             - Run in production mode"
	@echo ""
	@echo "🧹 Maintenance:"
	@echo "  make clean            - Clean build artifacts and ChromaDB data"
	@echo "  make kill             - Kill processes on ports 8000 and 3000"
	@echo ""

# Run both backend and frontend concurrently
dev: check-env
	@echo "🚀 Starting AgentOps AI Platform..."
	@echo ""
	@echo "   Backend:  http://localhost:8000"
	@echo "   Frontend: http://localhost:3000"
	@echo "   API Docs: http://localhost:8000/docs"
	@echo ""
	@echo "   Press Ctrl+C to stop both services"
	@echo ""
	@trap 'kill 0' INT; \
	$(MAKE) backend & \
	$(MAKE) frontend & \
	wait

# Start the backend (exports .env.local vars properly)
backend: check-env
	@echo "📡 Starting FastAPI backend on http://localhost:8000..."
	@cd "$(CURDIR)" && \
	export $$(grep -v '^#' .env.local | grep -v '^$$' | xargs) 2>/dev/null; \
	PYTHONPATH="$(CURDIR)/src:$(CURDIR):$$PYTHONPATH" \
	if [ -d "$(VENV)" ]; then \
		$(VENV_BIN)/uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000; \
	else \
		uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000; \
	fi

# Start the frontend
frontend:
	@echo "🌐 Starting Next.js frontend on http://localhost:3000..."
	@cd frontend && npm run dev

# View backend logs (useful if running in background)
logs:
	@echo "📋 Backend logs (press Ctrl+C to exit):"
	@tail -f backend.log 2>/dev/null || echo "No backend.log file found. Backend may not be running."

# Install all dependencies
install: install-backend install-frontend
	@echo ""
	@echo "✅ All dependencies installed!"
	@echo "   Run 'make dev' to start the platform"

# Install Python dependencies
install-backend:
	@echo "📦 Installing Python dependencies..."
	@if [ -d "$(VENV)" ]; then \
		echo "   Using virtual environment: $(VENV)"; \
		$(VENV_BIN)/pip install -r requirements.txt; \
	else \
		echo "   Using system Python (consider running 'make venv' first)"; \
		$(PIP) install -r requirements.txt; \
	fi

# Install Node.js dependencies
install-frontend:
	@echo "📦 Installing Node.js dependencies..."
	@cd frontend && npm install

# Create Python virtual environment
venv:
	@echo "🐍 Creating Python virtual environment..."
	@$(PYTHON) -m venv $(VENV)
	@echo "✅ Virtual environment created at ./$(VENV)"
	@echo ""
	@echo "   To activate it manually:"
	@echo "   source $(VENV_BIN)/activate"
	@echo ""
	@echo "   Now run: make install-backend"

# Upgrade all dependencies to latest versions
upgrade-deps:
	@echo "⬆️  Upgrading dependencies..."
	@echo ""
	@echo "📦 Upgrading Python dependencies..."
	@if [ -d "$(VENV)" ]; then \
		$(VENV_BIN)/pip install --upgrade pip setuptools wheel; \
		$(VENV_BIN)/pip install --upgrade -r requirements.txt; \
	else \
		$(PIP) install --upgrade pip setuptools wheel; \
		$(PIP) install --upgrade -r requirements.txt; \
	fi
	@echo ""
	@echo "📦 Upgrading Node.js dependencies..."
	@cd frontend && npm update
	@echo ""
	@echo "✅ All dependencies upgraded!"

# Check environment setup
check-env:
	@if [ ! -f ".env.local" ]; then \
		echo "⚠️  Warning: .env.local not found"; \
		echo "   Copy .env.example to .env.local and add your API keys"; \
		echo ""; \
		echo "   cp .env.example .env.local"; \
		echo ""; \
		exit 1; \
	fi

# Verify API keys and dependencies work
check: check-env
	@echo "🔍 Checking configuration..."
	@export $$(grep -v '^#' .env.local | grep -v '^$$' | xargs) 2>/dev/null; \
	python3 -c "import os; k=os.environ.get('GOOGLE_API_KEY',''); print('✅ GOOGLE_API_KEY set' if k else '❌ GOOGLE_API_KEY missing')"
	@export $$(grep -v '^#' .env.local | grep -v '^$$' | xargs) 2>/dev/null; \
	python3 -c "import os; k=os.environ.get('LANGSMITH_API_KEY',''); print('✅ LANGSMITH_API_KEY set' if k else '⚠️  LANGSMITH_API_KEY missing (optional)')"
	@export $$(grep -v '^#' .env.local | grep -v '^$$' | xargs) 2>/dev/null; \
	python3 -c "import os; k=os.environ.get('LANGFUSE_SECRET_KEY',''); print('✅ LANGFUSE_SECRET_KEY set' if k else '⚠️  LANGFUSE_SECRET_KEY missing (optional)')"
	@echo ""
	@python3 -c "import fastapi; print('✅ fastapi')" 2>/dev/null || echo "❌ fastapi missing (run make install)"
	@python3 -c "import langchain_google_genai; print('✅ langchain-google-genai')" 2>/dev/null || echo "❌ langchain-google-genai missing"
	@python3 -c "import langgraph; print('✅ langgraph')" 2>/dev/null || echo "❌ langgraph missing"
	@python3 -c "import chromadb; print('✅ chromadb')" 2>/dev/null || echo "❌ chromadb missing"
	@echo ""
	@echo "Done."

# Kill processes on backend/frontend ports
kill:
	@echo "🔪 Killing processes on ports 8000 and 3000..."
	@lsof -ti:8000 | xargs kill -9 2>/dev/null || true
	@lsof -ti:3000 | xargs kill -9 2>/dev/null || true
	@echo "✅ Ports cleared"

# Lint Python and TypeScript code
lint:
	@echo "🔍 Running linters..."
	@echo ""
	@echo "📝 Python (ruff)..."
	@if command -v ruff >/dev/null 2>&1; then \
		ruff check . --exclude venv --exclude frontend; \
	else \
		echo "   ⚠️  ruff not installed. Install with: pip install ruff"; \
	fi
	@echo ""
	@echo "📝 TypeScript (ESLint)..."
	@cd frontend && npm run lint || echo "   ⚠️  ESLint not configured or failed"
	@echo ""
	@echo "✅ Linting complete"

# Format Python and TypeScript code
format:
	@echo "✨ Formatting code..."
	@echo ""
	@echo "📝 Python (ruff format)..."
	@if command -v ruff >/dev/null 2>&1; then \
		ruff format . --exclude venv --exclude frontend; \
	else \
		echo "   ⚠️  ruff not installed. Install with: pip install ruff"; \
	fi
	@echo ""
	@echo "📝 TypeScript (Prettier)..."
	@if [ -f "frontend/node_modules/.bin/prettier" ]; then \
		cd frontend && npx prettier --write "**/*.{ts,tsx,js,jsx,json,css,md}"; \
	else \
		echo "   ⚠️  Prettier not installed. Run: cd frontend && npm install --save-dev prettier"; \
	fi
	@echo ""
	@echo "✅ Formatting complete"

# Run tests (placeholder for future test suite)
test:
	@echo "🧪 Running tests..."
	@echo ""
	@echo "📝 Python tests..."
	@if command -v pytest >/dev/null 2>&1; then \
		PYTHONPATH="$(CURDIR)/src:$(CURDIR):$$PYTHONPATH" pytest tests/ -v; \
	else \
		echo "   ⚠️  pytest not installed. Install with: pip install pytest"; \
		echo "   ℹ️  No tests directory found yet. Create tests/ to add tests."; \
	fi
	@echo ""
	@echo "📝 Frontend tests..."
	@if [ -f "frontend/package.json" ] && grep -q "\"test\"" frontend/package.json; then \
		cd frontend && npm test; \
	else \
		echo "   ℹ️  No frontend tests configured yet."; \
	fi
	@echo ""
	@echo "✅ Test run complete"

# Build frontend for production
build:
	@echo "🏗️  Building frontend for production..."
	@cd frontend && npm run build
	@echo "✅ Build complete! Output in frontend/.next/"

# Run in production mode
prod: check-env build
	@echo "🚀 Starting in production mode..."
	@echo ""
	@echo "   Backend:  http://localhost:8000"
	@echo "   Frontend: http://localhost:3000"
	@echo ""
	@trap 'kill 0' INT; \
	(cd "$(CURDIR)" && \
	 export $$(grep -v '^#' .env.local | grep -v '^$$' | xargs) 2>/dev/null; \
	 PYTHONPATH="$(CURDIR)/src:$(CURDIR):$$PYTHONPATH" \
	 uvicorn backend.main:app --host 0.0.0.0 --port 8000 --workers 4) & \
	(cd frontend && npm start) & \
	wait

# Security check - scan for secrets before pushing
security-check:
	@echo "🔒 Running security checks..."
	@./scripts/check-secrets.sh

# Pre-push checks - run before git push
pre-push: format lint security-check
	@echo ""
	@echo "✅ All pre-push checks passed!"
	@echo "   Safe to push to GitHub/Vercel/GCP"
	@echo ""
	@echo "   Next steps:"
	@echo "   git add ."
	@echo "   git commit -m 'your message'"
	@echo "   git push"

# Clean build artifacts and ChromaDB data
clean:
	@echo "🧹 Cleaning build artifacts..."
	@rm -rf frontend/.next
	@rm -rf frontend/node_modules/.cache
	@rm -rf frontend/out
	@rm -rf memory/chroma_db
	@rm -rf .pytest_cache
	@rm -rf .ruff_cache
	@rm -f backend.log
	@find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	@find . -name ".DS_Store" -type f -delete 2>/dev/null || true
	@echo "✅ Clean complete"
