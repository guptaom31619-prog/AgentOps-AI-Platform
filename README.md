# AgentOps AI Platform

> A production-ready multi-agent AI system built with **LangChain**, **LangGraph**, and **FastAPI**. Features semantic memory with vector search and comprehensive observability.

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://www.python.org/downloads/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109+-green.svg)](https://fastapi.tiangolo.com/)
[![Next.js](https://img.shields.io/badge/Next.js-14+-black.svg)](https://nextjs.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Quick Start](#quick-start)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Agent Pipeline](#agent-pipeline)
- [Memory System](#memory-system)
- [Observability](#observability)
- [Makefile Commands](#makefile-commands)
- [Deployment](#deployment)
- [Security](#security)
- [Performance](#performance)
- [Development Workflow](#development-workflow)
- [Contributing](#contributing)
- [Troubleshooting](#troubleshooting)
- [License](#license)

---

## Features

- **Multi-Agent System** -- Orchestrated workflow with Supervisor, Research, Execution, and Evaluator agents using LangGraph
- **Tool Integration** -- Web search with DuckDuckGo (easily extensible to add custom tools)
- **Semantic Memory** -- ChromaDB vector store for intelligent memory retrieval and context reuse
- **Observability** -- LangSmith and Langfuse integration for full tracing, metrics, and cost tracking
- **Self-Evaluation** -- Automatic quality control with retry mechanism (scores 1-10)
- **Security First** -- Zero hardcoded secrets, comprehensive `.gitignore`, deployment-ready
- **Production Ready** -- FastAPI backend with CORS, health checks, and structured logging
- **Modern UI** -- Next.js 14 with TypeScript, responsive design, real-time updates
- **Developer Experience** -- Hot reload, comprehensive Makefile, virtual environment support

## Tech Stack

**Backend:**
- [FastAPI](https://fastapi.tiangolo.com/) - High-performance Python web framework
- [LangChain](https://langchain.com/) - LLM application framework
- [LangGraph](https://langchain-ai.github.io/langgraph/) - Multi-agent orchestration
- [ChromaDB](https://www.trychroma.com/) - Vector database for semantic search
- [Uvicorn](https://www.uvicorn.org/) - ASGI server

**Frontend:**
- [Next.js 14](https://nextjs.org/) - React framework with App Router
- [TypeScript](https://www.typescriptlang.org/) - Type-safe JavaScript
- [React 18](https://react.dev/) - UI library

**AI & LLM:**
- [Google Gemini 2.0 Flash](https://ai.google.dev/) - Fast, cost-effective LLM
- [Google Embeddings](https://ai.google.dev/docs/embeddings) - Text embeddings for semantic search

**Observability:**
- [LangSmith](https://smith.langchain.com/) - LangChain tracing and debugging
- [Langfuse](https://langfuse.com/) - LLM observability and analytics

**Tools:**
- [DuckDuckGo Search](https://github.com/deedy5/duckduckgo_search) - Web search integration

## Architecture

```
┌──────────────────────────────────────────────┐
│              Frontend (Next.js)               │
└──────────────────┬───────────────────────────┘
                   │ HTTP
┌──────────────────┴───────────────────────────┐
│              Backend (FastAPI)                │
└──────────────────┬───────────────────────────┘
                   │
      ┌────────────┴────────────┐
      │                         │
┌─────┴──────┐         ┌───────┴─────────┐
│  LangGraph │         │  Observability  │
│  Workflow  │         │ (LangSmith /    │
│            │         │  Langfuse)      │
└─────┬──────┘         └─────────────────┘
      │
      ├── Supervisor Agent  (Planning)
      ├── Research Agent    (Context Gathering)
      ├── Execution Agent   (Output Generation)
      └── Evaluator Agent   (Quality Control)
```

---

## Quick Start

### Prerequisites

- **Python 3.10+** ([Download](https://www.python.org/downloads/))
- **Node.js 18+** ([Download](https://nodejs.org/))
- **Google Gemini API Key** ([Get Free Key](https://makersuite.google.com/app/apikey))

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/agentops-ai-platform.git
cd agentops-ai-platform

# 2. Create Python virtual environment (recommended)
make venv

# 3. Configure environment variables
cp .env.example .env.local
# Edit .env.local and add your GOOGLE_API_KEY

# 4. Install dependencies
make install

# 5. Start the application
make dev
```

This starts both the backend (port 8000) and frontend (port 3000) with one command.

**Open in browser:** http://localhost:3000

**API Documentation:** http://localhost:8000/docs

---

## Usage

### Web Interface

1. Open http://localhost:3000
2. Enter your goal (e.g., "Explain vector databases")
3. Click **Execute**
4. View the evaluation score and history

### API

```bash
# Execute a task
curl -X POST http://localhost:8000/run \
  -H "Content-Type: application/json" \
  -d '{"goal": "Explain vector databases"}'

# Get history
curl http://localhost:8000/history

# Health check
curl http://localhost:8000/health
```

**Response format:**
```json
{
  "final_output": "Vector databases are specialized systems...",
  "evaluation": {
    "passed": true,
    "score": 9,
    "reasons": ["Clear", "Accurate", "Well-structured"]
  },
  "memory_used": false
}
```

**Interactive API docs:** http://localhost:8000/docs

---

## Project Structure

```
AgentOps AI Platform/
├── backend/                       # FastAPI REST API
│   ├── main.py                    #   App entry point + health check
│   └── routers/
│       ├── run.py                 #   POST /run - task execution
│       └── history.py             #   GET /history - past runs
│
├── src/agentops_ai_platform/      # Core agent system
│   ├── agents/
│   │   ├── supervisor_agent.py    #   Planning + routing
│   │   ├── research_agent.py      #   Context gathering
│   │   ├── execution_agent.py     #   Output generation
│   │   └── evaluator_agent.py     #   Quality scoring
│   └── graphs/
│       └── main_graph.py          #   LangGraph workflow
│
├── memory/                        # Memory system
│   ├── memory_store.py            #   JSON storage + retrieval
│   └── vector_store.py            #   ChromaDB semantic search
│
├── tools/                         # Agent tools
│   └── web_search.py              #   DuckDuckGo integration
│
├── observability/                 # Tracing & monitoring
│   ├── langsmith.py               #   LangSmith client
│   ├── langfuse.py                #   Langfuse client
│   └── trace_utils.py             #   Unified trace helpers
│
├── frontend/                      # Next.js 14 UI
│   └── app/
│       ├── page.tsx               #   Main page
│       ├── layout.tsx             #   Root layout
│       ├── globals.css            #   Styles
│       └── components/
│           ├── AgentInput.tsx
│           ├── ResultDisplay.tsx
│           └── HistoryList.tsx
│
├── .github/                       # GitHub integration
│   ├── workflows/ci.yml           #   CI/CD pipeline
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── ISSUE_TEMPLATE/
│       ├── bug_report.md
│       └── feature_request.md
│
├── scripts/
│   └── check-secrets.sh           #   Pre-push security scanner
│
├── .env.example                   # Environment template (safe to commit)
├── .gitattributes                 # Git file handling rules
├── .gitignore                     # Secrets & build artifacts protection
├── requirements.txt               # Python dependencies
├── Makefile                       # Dev commands (make dev, make install, etc.)
├── CONTRIBUTING.md                # Contribution guidelines
├── DEPLOYMENT.md                  # Deployment guide (Vercel, GCP)
├── SECURITY.md                    # Security policy
├── LICENSE                        # MIT License
└── README.md
```

> `.env.local` (your secrets), `memory/memory.json`, and `memory/chroma_db/` are gitignored and never pushed.

---

## Agent Pipeline

```
User Goal → Supervisor → [Research] → Execution → Evaluator → Response
                              ↑                        │
                        (if needed)              retry if failed
```

| Agent | Role | What it does |
|-------|------|-------------|
| **Supervisor** | Planning | Creates plan, decides if research is needed, declares tools |
| **Research** | Context | Gathers information (only when Supervisor requests it) |
| **Execution** | Generation | Produces the output following the plan |
| **Evaluator** | Quality | Scores output 1-10, passes or triggers one retry |

**Model:** Google Gemini 2.0 Flash (all agents)
**Max retries:** 2 (one attempt + one retry)
**Memory:** Successful outputs (score >= 7) saved automatically

---

## Memory System

| Feature | Details |
|---------|---------|
| **Storage** | Automatic for score >= 7 |
| **Search** | Semantic similarity via Google embeddings |
| **Retrieval** | Supervisor finds relevant past tasks |
| **Limits** | Max 100 memories, 90-day retention |
| **Backend** | JSON + ChromaDB vector index |

High-quality outputs are embedded and indexed. Future similar tasks automatically retrieve and reuse knowledge.

---

## Observability

Both are **optional**. The system works without them.

### LangSmith

Full tracing of agent execution, LLM calls, and timing.

```bash
# In .env.local
LANGSMITH_API_KEY=your_key
LANGSMITH_PROJECT=agentops-ai-platform
LANGCHAIN_TRACING_V2=true
```

Dashboard: https://smith.langchain.com/

### Langfuse

Metrics, evaluation scores, and cost tracking.

```bash
# In .env.local
LANGFUSE_SECRET_KEY=sk-lf-...
LANGFUSE_PUBLIC_KEY=pk-lf-...
LANGFUSE_HOST=https://cloud.langfuse.com
```

Dashboard: https://cloud.langfuse.com/

---

## Makefile Commands

### Development
```bash
make dev              # Start backend + frontend
make backend          # Start backend only (port 8000)
make frontend         # Start frontend only (port 3000)
make logs             # View backend logs
```

### Installation & Setup
```bash
make install          # Install all dependencies
make install-backend  # Install Python dependencies
make install-frontend # Install Node.js dependencies
make venv             # Create Python virtual environment
make upgrade-deps     # Upgrade all dependencies to latest
```

### Code Quality & Testing
```bash
make check            # Verify API keys and dependencies
make lint             # Run linters (Python + TypeScript)
make format           # Auto-format code
make test             # Run all tests
make security-check   # Scan for secrets before pushing
make pre-push         # Full check before git push (format + lint + security)
```

### Build & Production
```bash
make build            # Build frontend for production
make prod             # Run in production mode
```

### Maintenance
```bash
make kill             # Kill processes on ports 8000/3000
make clean            # Clean build artifacts + ChromaDB data
```

Both backend and frontend support hot reload in development mode.

---

## Security

### Protected Files (Gitignored)

The `.gitignore` file protects:

**Environment & Secrets:**
- `.env.local` and all `.env.*` files (except `.env.example`)
- `*.pem`, `*.key`, `*.cert` - SSL/TLS certificates
- `credentials.json`, `service-account*.json` - GCP credentials
- `*-keyfile.json`, `gcloud-*.json` - Cloud provider keys

**User Data:**
- `memory/memory.json` - User conversation history
- `memory/chroma_db/` - Vector database storage
- `*.sqlite`, `*.db` - Any database files

**Build & Cache:**
- `__pycache__/`, `*.pyc` - Python bytecode
- `node_modules/`, `.next/` - Node.js dependencies and builds
- `.pytest_cache/`, `.ruff_cache/` - Test and linter caches
- `venv/`, `.venv/` - Python virtual environments

**IDE & OS:**
- `.vscode/`, `.idea/`, `.cursor/` - Editor settings
- `.DS_Store`, `Thumbs.db` - OS metadata

### Pre-Commit Security Checklist

**Automated Security Check:**

```bash
# Run comprehensive security scan (recommended before every push)
make pre-push

# Or run security check only
make security-check
```

This automated script checks:
- ✅ `.env.local` is not tracked by git
- ✅ `memory/memory.json` is not tracked
- ✅ No API keys in staged changes
- ✅ No hardcoded credentials
- ✅ Only `.env.example` is tracked
- ✅ No credential files are tracked

**Manual verification (optional):**

```bash
# 1. Verify no secrets in staged files
git status
# .env.local should NOT appear

# 2. Confirm .gitignore is working
git check-ignore .env.local memory/memory.json
# Should print both files

# 3. List all tracked files (verify no sensitive files)
git ls-files | grep -E "(\.env|secret|key|credential|password)"
# Should only show .env.example
```

### Deployment Environment Variables

**Set these in your deployment platform (Vercel/GCP/etc.):**

```bash
# Required
GOOGLE_API_KEY=your-actual-key-here
GEMINI_MODEL=gemini-2.0-flash

# Optional (Observability)
LANGSMITH_API_KEY=your-key
LANGSMITH_PROJECT=agentops-ai-platform
LANGCHAIN_TRACING_V2=true
LANGFUSE_SECRET_KEY=sk-lf-...
LANGFUSE_PUBLIC_KEY=pk-lf-...
LANGFUSE_HOST=https://cloud.langfuse.com
OBSERVABILITY_ENABLED=1
```

**Never hardcode these values in your code!** Always use environment variables.

### If Secrets Are Accidentally Leaked

1. **Immediately** revoke/rotate ALL exposed keys:
   - Google API Console: https://console.cloud.google.com/apis/credentials
   - LangSmith: https://smith.langchain.com/settings
   - Langfuse: https://cloud.langfuse.com/

2. **Check for unauthorized usage** in your API dashboards

3. **Update `.env.local`** with new keys

4. **Remove from git history:**
   ```bash
   # Install BFG Repo-Cleaner
   brew install bfg  # macOS
   
   # Remove sensitive data from history
   bfg --replace-text passwords.txt  # Create passwords.txt with leaked keys
   git reflog expire --expire=now --all
   git gc --prune=now --aggressive
   
   # Force push (DANGER: coordinate with team first)
   git push --force
   ```

5. **Enable GitHub secret scanning** (Settings → Security → Secret scanning)

### Security Best Practices

- ✅ **Never commit** `.env.local` or any file with real API keys
- ✅ **Use `.env.example`** as a template with placeholder values
- ✅ **Set secrets** in deployment platform UI (Vercel/GCP dashboard)
- ✅ **Rotate keys** regularly (every 90 days recommended)
- ✅ **Use separate keys** for development, staging, and production
- ✅ **Enable rate limiting** on your API keys
- ✅ **Monitor usage** in Google Cloud Console

---

## Troubleshooting

### Port already in use

```bash
make kill    # Kills processes on 8000 and 3000
make dev     # Restart
```

### Missing GOOGLE_API_KEY

```bash
make check   # Shows which keys are set/missing
```

### Frontend not loading

```bash
cd frontend && rm -rf node_modules .next && npm install && npm run dev
```

### ChromaDB errors

```bash
make clean   # Wipes ChromaDB data and rebuilds on next run
make dev
```

---

## Deployment

### Vercel (Recommended for Full-Stack)

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https://github.com/yourusername/agentops-ai-platform)

**Manual deployment:**

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
vercel

# Set environment variables in Vercel dashboard:
# Settings → Environment Variables
```

**Required environment variables:**
- `GOOGLE_API_KEY` - Your Google Gemini API key
- `GEMINI_MODEL` - Model name (default: gemini-2.0-flash)

**Optional environment variables (observability):**
- `LANGSMITH_API_KEY` - For tracing
- `LANGSMITH_PROJECT` - Project name
- `LANGCHAIN_TRACING_V2` - Set to "true"
- `LANGCHAIN_API_KEY` - Same as LANGSMITH_API_KEY (required by LangChain SDK)
- `LANGCHAIN_ENDPOINT` - LangSmith API endpoint
- `LANGFUSE_SECRET_KEY` - For observability
- `LANGFUSE_PUBLIC_KEY` - Langfuse public key
- `LANGFUSE_HOST` - Langfuse host URL
- `OBSERVABILITY_ENABLED` - Set to "1"

**Note:** Vercel automatically detects Next.js and Python (FastAPI) in monorepo structure.

### Google Cloud Platform (GCP)

```bash
# 1. Create new GCP project
gcloud projects create agentops-ai-platform

# 2. Enable required APIs
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com

# 3. Deploy backend to Cloud Run
gcloud run deploy agentops-backend \
  --source . \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars GOOGLE_API_KEY=your-key

# 4. Deploy frontend to Cloud Run or Firebase Hosting
cd frontend && npm run build
firebase deploy
```

### Docker (Self-Hosted)

```bash
# Coming soon - Docker support planned
```

### Environment Variables for Production

**Required:**
- `GOOGLE_API_KEY` - Your Google Gemini API key

**Optional (but recommended for observability):**
- `LANGSMITH_API_KEY` - For LangChain tracing
- `LANGSMITH_PROJECT` - Project name in LangSmith
- `LANGCHAIN_TRACING_V2=true` - Enable tracing
- `LANGCHAIN_API_KEY` - Same as LANGSMITH_API_KEY
- `LANGCHAIN_ENDPOINT` - LangSmith API endpoint
- `LANGFUSE_SECRET_KEY` - For Langfuse observability
- `LANGFUSE_PUBLIC_KEY` - Langfuse public key
- `LANGFUSE_HOST` - Langfuse host URL
- `OBSERVABILITY_ENABLED=1` - Enable observability features

**Never commit:**
- `.env.local` - Local development secrets
- `memory/memory.json` - User data
- `memory/chroma_db/` - Vector database

---

## Performance

| Metric | Value |
|--------|-------|
| **Execution time** | 10-20 seconds |
| **Cost per task** | ~$0.001 (Gemini 2.0 Flash) |
| **Monthly cost** (1000 tasks) | ~$1 |
| **Scalability** | Stateless design, horizontal scaling ready |

---

## Development Workflow

### Code Quality

```bash
# Format code before committing
make format

# Run linters
make lint

# Run tests
make test
```

### Git Workflow

```bash
# 1. Create feature branch
git checkout -b feature/your-feature-name

# 2. Make changes and test
make dev  # Test locally

# 3. Format and lint
make format
make lint

# 4. Commit changes
git add .
git commit -m "feat: Add your feature description"

# 5. Push to GitHub
git push origin feature/your-feature-name
```

## Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for full details.

1. **Fork** the repository
2. **Clone** your fork: `git clone https://github.com/yourusername/agentops-ai-platform.git`
3. **Create** feature branch: `git checkout -b feature/amazing-feature`
4. **Make** your changes and test thoroughly
5. **Run** pre-push checks: `make pre-push`
6. **Commit** changes: `git commit -m 'feat: Add amazing feature'`
7. **Push** to branch: `git push origin feature/amazing-feature`
8. **Open** a Pull Request

---

## License

MIT License -- see [LICENSE](LICENSE) for details.

---

## Documentation

| Document | Description |
|----------|-------------|
| [README.md](README.md) | Main documentation (this file) |
| [DEPLOYMENT.md](DEPLOYMENT.md) | Deployment guide for Vercel, GCP |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contribution guidelines |
| [SECURITY.md](SECURITY.md) | Security policy and vulnerability reporting |
| [LICENSE](LICENSE) | MIT License |

---

## Acknowledgments

- [LangChain](https://langchain.com/) & [LangGraph](https://langchain-ai.github.io/langgraph/) -- Agent framework
- [Google Gemini](https://ai.google.dev/) -- LLM
- [ChromaDB](https://www.trychroma.com/) -- Vector store
- [LangSmith](https://smith.langchain.com/) & [Langfuse](https://langfuse.com/) -- Observability
- [FastAPI](https://fastapi.tiangolo.com/) -- Backend
- [Next.js](https://nextjs.org/) -- Frontend

---

## Support

- **Issues:** [GitHub Issues](https://github.com/yourusername/agentops-ai-platform/issues)
- **Discussions:** [GitHub Discussions](https://github.com/yourusername/agentops-ai-platform/discussions)
- **Security:** See [SECURITY.md](SECURITY.md) for reporting vulnerabilities

---

**Made with ❤️ by the AgentOps team**
