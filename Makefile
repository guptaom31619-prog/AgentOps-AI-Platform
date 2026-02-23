# AgentOps AI Platform - Makefile
# Run the entire platform with: make dev

.PHONY: dev backend frontend install install-backend install-frontend clean kill check help

# Default target - show help
help:
	@echo "AgentOps AI Platform - Available Commands"
	@echo ""
	@echo "  make dev              - Start both backend and frontend (localhost)"
	@echo "  make install          - Install all dependencies"
	@echo "  make backend          - Start only the backend (port 8000)"
	@echo "  make frontend         - Start only the frontend (port 3000)"
	@echo "  make install-backend  - Install Python dependencies"
	@echo "  make install-frontend - Install Node.js dependencies"
	@echo "  make kill             - Kill processes on ports 8000 and 3000"
	@echo "  make check            - Verify API keys and dependencies"
	@echo "  make clean            - Clean build artifacts and ChromaDB data"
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
	uvicorn backend.main:app --reload --host 0.0.0.0 --port 8000

# Start the frontend
frontend:
	@echo "🌐 Starting Next.js frontend on http://localhost:3000..."
	@cd frontend && npm run dev

# Install all dependencies
install: install-backend install-frontend
	@echo ""
	@echo "✅ All dependencies installed!"
	@echo "   Run 'make dev' to start the platform"

# Install Python dependencies
install-backend:
	@echo "📦 Installing Python dependencies..."
	pip3 install -r requirements.txt

# Install Node.js dependencies
install-frontend:
	@echo "📦 Installing Node.js dependencies..."
	cd frontend && npm install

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

# Clean build artifacts and ChromaDB data
clean:
	@echo "🧹 Cleaning build artifacts..."
	rm -rf frontend/.next
	rm -rf frontend/node_modules/.cache
	rm -rf memory/chroma_db
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	@echo "✅ Clean complete"
