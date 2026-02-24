# Security Policy

## Reporting Security Vulnerabilities

If you discover a security vulnerability in AgentOps AI Platform, please report it by emailing **security@agentops-ai.dev** (or open a private [GitHub security advisory](https://github.com/om-gupta-30/AgentOps-AI-Platform/security/advisories/new)) or opening a private security advisory on GitHub.

**Please do not** report security vulnerabilities through public GitHub issues.

### What to Include

- Description of the vulnerability
- Steps to reproduce the issue
- Potential impact
- Suggested fix (if available)

We will respond within 48 hours and work with you to address the issue.

---

## Security Best Practices

### Environment Variables

**✅ DO:**
- Store all secrets in `.env.local` (never committed)
- Use `.env.example` as a template with placeholder values
- Set production secrets in deployment platform UI (Vercel, GCP, etc.)
- Use separate API keys for development, staging, and production
- Rotate keys every 90 days
- Enable rate limiting on API keys

**❌ DON'T:**
- Hardcode API keys or secrets in source code
- Commit `.env.local` or any file with real credentials
- Share API keys in chat, email, or documentation
- Use production keys in development
- Store secrets in frontend code (they're visible to users)

### Git Security

**Before every commit:**

```bash
# 1. Check what will be committed
git status

# 2. Verify sensitive files are ignored
git check-ignore .env.local memory/memory.json
# Should print both files

# 3. Scan staged changes for secrets
git diff --cached | grep -iE "(AIza|sk-|pk-lf|sk-lf|api[_-]?key.*['\"][A-Za-z0-9]{20,})"
# Should return nothing
```

**Protected by `.gitignore`:**
- `.env.local` and all `.env.*` files (except `.env.example`)
- `memory/memory.json` - User data
- `memory/chroma_db/` - Vector database
- `*.pem`, `*.key`, `*.cert` - Certificates
- `credentials.json`, `service-account*.json` - Cloud credentials
- `venv/`, `node_modules/` - Dependencies

### API Key Management

**Google Gemini API Key:**
- Get free key: https://makersuite.google.com/app/apikey
- Set usage quotas in Google Cloud Console
- Monitor usage regularly
- Enable API key restrictions (HTTP referrers, IP addresses)

**LangSmith API Key:**
- Get key: https://smith.langchain.com/settings
- Optional but recommended for debugging
- Separate keys for dev/prod

**Langfuse Keys:**
- Get keys: https://cloud.langfuse.com/
- Optional but recommended for analytics
- Use separate projects for dev/prod

### Deployment Security

**Vercel:**
- Set environment variables in Vercel dashboard (Settings → Environment Variables)
- Use separate environments for Preview and Production
- Enable Vercel Authentication for sensitive deployments
- Review deployment logs for exposed secrets

**Google Cloud Platform:**
- Use Secret Manager for sensitive data
- Enable Cloud Audit Logs
- Set up IAM roles with least privilege
- Use service accounts, not user accounts

**General:**
- Enable HTTPS only (no HTTP)
- Set CORS policies to specific origins in production
- Use security headers (CSP, HSTS, X-Frame-Options)
- Regular dependency updates for security patches

### Code Security

**Backend (FastAPI):**
- Input validation with Pydantic models
- Rate limiting (implement for production)
- Authentication/authorization (add for production)
- SQL injection prevention (use parameterized queries)
- CORS configured for specific origins in production

**Frontend (Next.js):**
- Never store secrets in frontend code
- Sanitize user input before rendering
- Use environment variables for API endpoints
- Implement CSP headers

### Dependency Security

```bash
# Check for known vulnerabilities
pip install safety
safety check -r requirements.txt

# Update dependencies
make upgrade-deps

# Audit npm packages
cd frontend && npm audit
npm audit fix
```

### Incident Response

**If secrets are leaked:**

1. **Immediately revoke** all exposed keys:
   - Google API Console: https://console.cloud.google.com/apis/credentials
   - LangSmith: https://smith.langchain.com/settings
   - Langfuse: https://cloud.langfuse.com/

2. **Generate new keys** and update `.env.local`

3. **Check for unauthorized usage** in API dashboards

4. **Remove from git history:**
   ```bash
   # Install BFG Repo-Cleaner
   brew install bfg  # macOS
   apt-get install bfg  # Linux
   
   # Create file with leaked secrets (one per line)
   echo "AIzaSyC..." > secrets.txt
   
   # Remove from history
   bfg --replace-text secrets.txt
   git reflog expire --expire=now --all
   git gc --prune=now --aggressive
   
   # Force push (coordinate with team first!)
   git push --force
   ```

5. **Enable GitHub secret scanning** (Settings → Security → Secret scanning)

6. **Monitor** for suspicious activity for 30 days

---

## Security Features

### Current Implementation

- ✅ Comprehensive `.gitignore` for secrets and sensitive data
- ✅ Environment variable-based configuration
- ✅ CORS middleware for cross-origin protection
- ✅ Input validation with Pydantic
- ✅ Health check endpoint for monitoring
- ✅ Structured error handling

### Planned Enhancements

- 🔄 Rate limiting middleware
- 🔄 API key authentication
- 🔄 Request/response logging
- 🔄 Security headers (CSP, HSTS)
- 🔄 Input sanitization for XSS prevention
- 🔄 Automated security scanning in CI/CD

---

## Compliance

### Data Privacy

- User conversation data stored locally in `memory/memory.json`
- Vector embeddings stored in `memory/chroma_db/`
- No data sent to third parties except:
  - Google Gemini API (for LLM inference)
  - LangSmith/Langfuse (if enabled, for observability)

### Data Retention

- Memories automatically expire after 90 days
- Maximum 100 memories stored
- Users can clear data with `make clean`

---

## Contact

For security concerns, contact: **security@agentops-ai.dev** (or open a private [GitHub security advisory](https://github.com/om-gupta-30/AgentOps-AI-Platform/security/advisories/new))

Last updated: February 24, 2026
