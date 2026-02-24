# Contributing to AgentOps AI Platform

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing to the project.

---

## Getting Started

### Prerequisites

- Python 3.10 or higher
- Node.js 18 or higher
- Git
- Google Gemini API key (free tier available)

### Development Setup

```bash
# 1. Fork and clone the repository
git clone https://github.com/yourusername/agentops-ai-platform.git
cd agentops-ai-platform

# 2. Create Python virtual environment
make venv

# 3. Set up environment variables
cp .env.example .env.local
# Edit .env.local and add your GOOGLE_API_KEY

# 4. Install dependencies
make install

# 5. Start development servers
make dev
```

---

## Development Workflow

### Making Changes

1. **Create a feature branch:**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** in the appropriate directory:
   - Backend API: `backend/`
   - Agents: `src/agentops_ai_platform/agents/`
   - Frontend: `frontend/`
   - Tools: `tools/`
   - Memory: `memory/`
   - Observability: `observability/`

3. **Test your changes:**
   ```bash
   make dev  # Start development servers
   # Test manually in browser or with curl
   ```

4. **Format your code:**
   ```bash
   make format  # Auto-format Python and TypeScript
   ```

5. **Run linters:**
   ```bash
   make lint  # Check for code issues
   ```

6. **Commit your changes:**
   ```bash
   git add .
   git commit -m "feat: Add amazing feature"
   ```

7. **Push to your fork:**
   ```bash
   git push origin feature/your-feature-name
   ```

8. **Open a Pull Request** on GitHub

---

## Code Style

### Python

- Follow [PEP 8](https://pep8.org/) style guide
- Use type hints for function parameters and return values
- Maximum line length: 88 characters (Black/Ruff default)
- Use docstrings for all public functions and classes
- Format with: `make format` (uses Ruff)

**Example:**

```python
def calculate_score(output: str, criteria: list[str]) -> int:
    """
    Calculate quality score for agent output.
    
    Args:
        output: The agent's output text
        criteria: List of evaluation criteria
        
    Returns:
        Score from 1-10
    """
    # Implementation here
    return score
```

### TypeScript/React

- Use TypeScript for all new code
- Follow React best practices and hooks conventions
- Use functional components (no class components)
- Format with Prettier
- Lint with ESLint

**Example:**

```typescript
interface AgentResponse {
  final_output: string;
  evaluation: {
    passed: boolean;
    score: number;
  };
}

export function ResultDisplay({ result }: { result: AgentResponse }) {
  return (
    <div>
      {result.final_output}
    </div>
  );
}
```

---

## Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

**Types:**
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, no logic change)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks

**Examples:**
```bash
feat(agents): Add code generation agent
fix(memory): Resolve ChromaDB connection timeout
docs(readme): Update installation instructions
refactor(backend): Simplify router structure
```

---

## Testing

### Python Tests

```bash
# Install pytest
pip install pytest pytest-asyncio

# Run tests
make test

# Run specific test file
pytest tests/test_agents.py -v

# Run with coverage
pytest --cov=src --cov-report=html
```

### Frontend Tests

```bash
# Run tests
cd frontend && npm test

# Run with coverage
npm test -- --coverage
```

### Manual Testing

```bash
# Start development servers
make dev

# Test API endpoints
curl -X POST http://localhost:8000/run \
  -H "Content-Type: application/json" \
  -d '{"goal": "Test query"}'

# Check health
curl http://localhost:8000/health
```

---

## Adding New Features

### Adding a New Agent

1. Create agent file in `src/agentops_ai_platform/agents/`
2. Define agent function with proper type hints
3. Add to workflow in `src/agentops_ai_platform/graphs/main_graph.py`
4. Update documentation

### Adding a New Tool

1. Create tool file in `tools/`
2. Implement tool function following LangChain tool pattern
3. Register in `tools/__init__.py`
4. Add to agent's tool list
5. Document usage

### Adding a New API Endpoint

1. Create router file in `backend/routers/`
2. Define endpoints with proper Pydantic models
3. Register router in `backend/main.py`
4. Add tests
5. Update API documentation

---

## Pull Request Guidelines

### Before Submitting

- ✅ Code is formatted (`make format`)
- ✅ Linters pass (`make lint`)
- ✅ Tests pass (`make test`)
- ✅ Documentation is updated
- ✅ No secrets or API keys in code
- ✅ Commit messages follow conventions
- ✅ Branch is up to date with main

### PR Description Template

```markdown
## Summary
Brief description of changes

## Changes
- Added X feature
- Fixed Y bug
- Updated Z documentation

## Testing
- [ ] Tested locally with `make dev`
- [ ] All tests pass
- [ ] No linter errors
- [ ] Verified no secrets in code

## Screenshots (if applicable)
[Add screenshots for UI changes]

## Related Issues
Closes #123
```

### Review Process

1. Automated checks run (linting, tests)
2. Code review by maintainers
3. Address feedback
4. Approval and merge

---

## Project Structure Guidelines

### Directory Organization

```
AgentOps AI Platform/
├── backend/              # FastAPI application
│   ├── main.py           # App entry point
│   └── routers/          # API endpoints
│
├── src/agentops_ai_platform/  # Core agent system
│   ├── agents/           # Agent implementations
│   └── graphs/           # LangGraph workflows
│
├── memory/               # Memory and storage
├── tools/                # Agent tools
├── observability/        # Tracing and monitoring
├── frontend/             # Next.js UI
└── tests/                # Test files (mirror src structure)
```

### File Naming Conventions

- Python: `snake_case.py`
- TypeScript: `PascalCase.tsx` for components, `camelCase.ts` for utilities
- Tests: `test_*.py` or `*.test.ts`
- Config: `lowercase.config.js`

---

## Code Review Checklist

### For Reviewers

- [ ] Code follows project style guidelines
- [ ] Changes are well-documented
- [ ] Tests are included and pass
- [ ] No security vulnerabilities introduced
- [ ] No performance regressions
- [ ] Error handling is appropriate
- [ ] Logging is adequate
- [ ] No hardcoded values (use config/env vars)

### For Contributors

- [ ] Self-reviewed code before submitting
- [ ] Added tests for new functionality
- [ ] Updated documentation
- [ ] Checked for console errors/warnings
- [ ] Verified backward compatibility
- [ ] No unnecessary dependencies added

---

## Getting Help

- **Documentation:** See [README.md](README.md)
- **Issues:** Check [existing issues](https://github.com/yourusername/agentops-ai-platform/issues)
- **Discussions:** Use [GitHub Discussions](https://github.com/yourusername/agentops-ai-platform/discussions)
- **Security:** See [SECURITY.md](SECURITY.md)

---

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to AgentOps AI Platform! 🚀
