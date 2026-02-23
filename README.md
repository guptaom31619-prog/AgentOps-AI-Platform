# AgentOps AI Platform

A multi-agent AI system built with **LangChain**, **LangGraph**, and **FastAPI**. Features semantic memory with vector search and comprehensive observability.

[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://www.python.org/downloads/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109+-green.svg)](https://fastapi.tiangolo.com/)
[![Next.js](https://img.shields.io/badge/Next.js-14+-black.svg)](https://nextjs.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## Features

- **Multi-Agent System** -- Orchestrated workflow with Supervisor, Research, Execution, and Evaluator agents
- **Tool Integration** -- Web search with DuckDuckGo (easily extensible)
- **Semantic Memory** -- ChromaDB vector store for intelligent memory retrieval
- **Observability** -- LangSmith and Langfuse integration for full tracing
- **Self-Evaluation** -- Automatic quality control with retry mechanism
- **Security First** -- Zero hardcoded secrets, comprehensive `.gitignore`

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
# 1. Clone
git clone <your-repo-url>
cd "AgentOps AI Platorm"

# 2. Configure environment
cp .env.example .env.local
# Edit .env.local and add your GOOGLE_API_KEY

# 3. Install dependencies
make install

# 4. Start the application
make dev
```

This starts both the backend (port 8000) and frontend (port 3000) with one command.

**Open in browser:** http://localhost:3000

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
├── .env.example                   # Environment template (safe to commit)
├── .gitignore                     # Secrets & build artifacts protection
├── requirements.txt               # Python dependencies
├── Makefile                       # Dev commands (make dev, make install, etc.)
├── LICENSE                        # MIT License
└── README.md
```

> `.env.local` (your secrets), `memory/memory.json`, and `memory/chroma_db/` are gitignored and stay local.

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

```bash
make dev              # Start backend + frontend
make backend          # Start backend only (port 8000)
make frontend         # Start frontend only (port 3000)
make install          # Install all dependencies
make install-backend  # Install Python dependencies
make install-frontend # Install Node.js dependencies
make check            # Verify API keys and dependencies
make kill             # Kill processes on ports 8000/3000
make clean            # Clean build artifacts + ChromaDB data
```

Both backend and frontend support hot reload.

---

## Security

### What's protected (gitignored)

- `.env.local` and all `.env.*` files (your secrets)
- `memory/memory.json` (user data)
- `memory/chroma_db/` (vector database)
- `*.pem`, `*.key`, `credentials.json`, `service-account*.json`

### Before pushing to GitHub

```bash
# Verify no secrets will be committed
git status
# .env.local should NOT appear

# Double-check .gitignore
git check-ignore .env.local
# Should print ".env.local"

# Search staged files for API key patterns
git diff --cached | grep -iE "(AIza|sk-|pk-lf|sk-lf)"
# Should return nothing
```

### If secrets are accidentally leaked

1. **Immediately** revoke/rotate all exposed keys
2. Check Google API Console for unauthorized usage
3. Update `.env.local` with new keys
4. Use [BFG Repo-Cleaner](https://rtyley.github.io/bfg-repo-cleaner/) to remove from git history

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

## Performance

| Metric | Value |
|--------|-------|
| **Execution time** | 10-20 seconds |
| **Cost per task** | ~$0.001 (Gemini 2.0 Flash) |
| **Monthly cost** (1000 tasks) | ~$1 |

---

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m 'Add your feature'`
4. Push to branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## License

MIT License -- see [LICENSE](LICENSE) for details.

---

## Acknowledgments

- [LangChain](https://langchain.com/) & [LangGraph](https://langchain-ai.github.io/langgraph/) -- Agent framework
- [Google Gemini](https://ai.google.dev/) -- LLM
- [ChromaDB](https://www.trychroma.com/) -- Vector store
- [LangSmith](https://smith.langchain.com/) & [Langfuse](https://langfuse.com/) -- Observability
- [FastAPI](https://fastapi.tiangolo.com/) -- Backend
- [Next.js](https://nextjs.org/) -- Frontend
