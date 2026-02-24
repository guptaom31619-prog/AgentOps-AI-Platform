# Deployment Guide

Complete guide for deploying AgentOps AI Platform to various platforms.

---

## Pre-Deployment Checklist

### Security Verification

```bash
# Run automated security check
make security-check

# Should show:
# ✅ .env.local is properly ignored
# ✅ memory/memory.json is properly ignored
# ✅ No API keys detected in staged changes
# ✅ No hardcoded credentials detected
# ✅ Only .env.example is tracked
# ✅ No credential files tracked
```

### Code Quality

```bash
# Format code
make format

# Run linters
make lint

# Run tests
make test

# Or run all checks at once
make pre-push
```

### Build Verification

```bash
# Test production build locally
make build

# Verify build output
ls -la frontend/.next
```

---

## Deployment Options

### Option 1: Vercel (Recommended)

**Best for:** Quick deployment, automatic scaling, serverless

**Steps:**

1. **Install Vercel CLI:**
   ```bash
   npm i -g vercel
   ```

2. **Login to Vercel:**
   ```bash
   vercel login
   ```

3. **Deploy:**
   ```bash
   vercel
   ```

4. **Set Environment Variables:**
   - Go to Vercel Dashboard → Your Project → Settings → Environment Variables
   - Add the following:

   **Required:**
   - `GOOGLE_API_KEY` - Your Google Gemini API key
   - `GEMINI_MODEL` - `gemini-2.0-flash`

   **Optional (Observability):**
   - `LANGSMITH_API_KEY`
   - `LANGSMITH_PROJECT` - `agentops-ai-platform`
   - `LANGCHAIN_TRACING_V2` - `true`
   - `LANGFUSE_SECRET_KEY`
   - `LANGFUSE_PUBLIC_KEY`
   - `LANGFUSE_HOST` - `https://cloud.langfuse.com`
   - `OBSERVABILITY_ENABLED` - `1`

5. **Deploy to Production:**
   ```bash
   vercel --prod
   ```

**Vercel Configuration:**

Vercel automatically detects:
- Next.js frontend in `/frontend`
- Python (FastAPI) backend in `/backend`
- Monorepo structure

**URLs after deployment:**
- Frontend: `https://your-project.vercel.app`
- API: `https://your-project.vercel.app/api` (or separate backend URL)
- API Docs: `https://your-project.vercel.app/docs`

---

### Option 2: Google Cloud Platform (GCP)

**Best for:** Full control, custom infrastructure, enterprise needs

#### Backend Deployment (Cloud Run)

1. **Install gcloud CLI:**
   ```bash
   # macOS
   brew install google-cloud-sdk
   
   # Or download from: https://cloud.google.com/sdk/docs/install
   ```

2. **Initialize gcloud:**
   ```bash
   gcloud init
   gcloud auth login
   ```

3. **Create GCP project:**
   ```bash
   gcloud projects create agentops-ai-platform --name="AgentOps AI Platform"
   gcloud config set project agentops-ai-platform
   ```

4. **Enable required APIs:**
   ```bash
   gcloud services enable run.googleapis.com
   gcloud services enable cloudbuild.googleapis.com
   gcloud services enable secretmanager.googleapis.com
   ```

5. **Store secrets in Secret Manager:**
   ```bash
   # Add Google API key
   echo -n "your-actual-api-key" | gcloud secrets create google-api-key --data-file=-
   
   # Add other secrets as needed
   echo -n "your-langsmith-key" | gcloud secrets create langsmith-api-key --data-file=-
   ```

6. **Create Dockerfile for backend:**
   ```dockerfile
   FROM python:3.10-slim
   
   WORKDIR /app
   
   COPY requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt
   
   COPY . .
   
   ENV PYTHONPATH=/app/src:/app
   
   CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000"]
   ```

7. **Deploy to Cloud Run:**
   ```bash
   gcloud run deploy agentops-backend \
     --source . \
     --platform managed \
     --region us-central1 \
     --allow-unauthenticated \
     --set-secrets GOOGLE_API_KEY=google-api-key:latest \
     --memory 1Gi \
     --cpu 1 \
     --max-instances 10
   ```

#### Frontend Deployment (Cloud Run or Firebase Hosting)

**Option A: Cloud Run**

```bash
cd frontend

# Create Dockerfile
cat > Dockerfile << 'EOF'
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

ENV NODE_ENV=production

CMD ["npm", "start"]
EOF

# Deploy
gcloud run deploy agentops-frontend \
  --source . \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

**Option B: Firebase Hosting**

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init hosting

# Build and deploy
cd frontend
npm run build
firebase deploy
```

---

### Option 3: Docker Compose (Self-Hosted)

**Best for:** Local deployment, on-premise servers, development teams

1. **Create `docker-compose.yml`:**
   ```yaml
   version: '3.8'
   
   services:
     backend:
       build:
         context: .
         dockerfile: Dockerfile.backend
       ports:
         - "8000:8000"
       environment:
         - GOOGLE_API_KEY=${GOOGLE_API_KEY}
         - GEMINI_MODEL=${GEMINI_MODEL}
         - LANGSMITH_API_KEY=${LANGSMITH_API_KEY}
         - LANGFUSE_SECRET_KEY=${LANGFUSE_SECRET_KEY}
       volumes:
         - ./memory:/app/memory
       restart: unless-stopped
   
     frontend:
       build:
         context: ./frontend
         dockerfile: Dockerfile
       ports:
         - "3000:3000"
       environment:
         - NEXT_PUBLIC_API_URL=http://localhost:8000
       depends_on:
         - backend
       restart: unless-stopped
   ```

2. **Deploy:**
   ```bash
   docker-compose up -d
   ```

---

## Environment Variables by Platform

### Vercel

Set in: Dashboard → Project → Settings → Environment Variables

| Variable | Required | Example |
|----------|----------|---------|
| `GOOGLE_API_KEY` | ✅ Yes | `AIzaSyC...` |
| `GEMINI_MODEL` | ✅ Yes | `gemini-2.0-flash` |
| `LANGSMITH_API_KEY` | ⚠️ Optional | `lsv2_pt_...` |
| `LANGSMITH_PROJECT` | ⚠️ Optional | `agentops-ai-platform` |
| `LANGCHAIN_TRACING_V2` | ⚠️ Optional | `true` |
| `LANGFUSE_SECRET_KEY` | ⚠️ Optional | `sk-lf-...` |
| `LANGFUSE_PUBLIC_KEY` | ⚠️ Optional | `pk-lf-...` |
| `LANGFUSE_HOST` | ⚠️ Optional | `https://cloud.langfuse.com` |
| `OBSERVABILITY_ENABLED` | ⚠️ Optional | `1` |

### GCP (Cloud Run)

Use Secret Manager for sensitive values:

```bash
# Create secrets
gcloud secrets create google-api-key --data-file=-
gcloud secrets create langsmith-api-key --data-file=-

# Grant access to Cloud Run service
gcloud secrets add-iam-policy-binding google-api-key \
  --member="serviceAccount:PROJECT_NUMBER-compute@developer.gserviceaccount.com" \
  --role="roles/secretmanager.secretAccessor"
```

### Docker

Use `.env` file (not committed):

```bash
# Create .env for Docker
cp .env.example .env
# Edit .env with your actual values

# Docker Compose will automatically load .env
docker-compose up -d
```

---

## Post-Deployment Verification

### Health Check

```bash
# Check backend health
curl https://your-domain.com/health

# Expected response:
# {
#   "status": "healthy",
#   "version": "0.1.0",
#   "service": "agentops-ai-backend"
# }
```

### API Test

```bash
# Test the /run endpoint
curl -X POST https://your-domain.com/run \
  -H "Content-Type: application/json" \
  -d '{"goal": "Test deployment"}'

# Should return:
# {
#   "final_output": "...",
#   "evaluation": { "passed": true, "score": 8 },
#   "memory_used": false
# }
```

### Frontend Test

1. Open `https://your-domain.com` in browser
2. Enter a test goal
3. Click Execute
4. Verify response appears

---

## Monitoring & Observability

### LangSmith Dashboard

1. Go to https://smith.langchain.com/
2. Select your project
3. View traces, metrics, and performance

### Langfuse Dashboard

1. Go to https://cloud.langfuse.com/
2. View LLM calls, costs, and analytics

### Application Logs

**Vercel:**
- Dashboard → Your Project → Deployments → View Function Logs

**GCP Cloud Run:**
```bash
gcloud run services logs read agentops-backend --limit 50
```

**Docker:**
```bash
docker-compose logs -f backend
```

---

## Scaling Considerations

### Vercel
- Automatically scales based on traffic
- Serverless functions have 10-second timeout (upgrade for longer)
- Consider Vercel Pro for higher limits

### GCP Cloud Run
- Set `--max-instances` to control scaling
- Set `--min-instances` for faster cold starts
- Configure memory and CPU based on load

### Cost Optimization

- Use Gemini 2.0 Flash (cheapest, fastest)
- Enable caching for repeated queries
- Set rate limits on API keys
- Monitor usage in Google Cloud Console

---

## Rollback Procedure

### Vercel
```bash
# List deployments
vercel ls

# Rollback to previous deployment
vercel rollback [deployment-url]
```

### GCP Cloud Run
```bash
# List revisions
gcloud run revisions list --service agentops-backend

# Rollback to previous revision
gcloud run services update-traffic agentops-backend \
  --to-revisions REVISION_NAME=100
```

### Docker
```bash
# Pull previous image
docker pull your-registry/agentops-backend:previous-tag

# Restart with previous version
docker-compose down
docker-compose up -d
```

---

## Troubleshooting Deployment

### "Module not found" errors

**Vercel:**
- Verify `requirements.txt` includes all dependencies
- Check build logs for installation errors

**GCP:**
- Ensure Dockerfile copies all necessary files
- Verify PYTHONPATH is set correctly

### CORS errors

Update CORS settings in `backend/main.py`:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://your-frontend-domain.com"],  # Specific domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### Environment variables not loading

**Vercel:**
- Verify variables are set for correct environment (Production/Preview)
- Check variable names match exactly (case-sensitive)

**GCP:**
- Verify secrets are created and accessible
- Check IAM permissions for service account

### Memory/ChromaDB issues

- ChromaDB may not persist in serverless environments
- Consider using external vector database (Pinecone, Weaviate)
- Or use stateful deployment (GCP Cloud Run with volumes)

---

## Security Checklist for Production

- [ ] All secrets stored in platform's secret manager (not in code)
- [ ] CORS configured for specific domains (not `*`)
- [ ] Rate limiting enabled
- [ ] HTTPS only (no HTTP)
- [ ] API authentication implemented (if needed)
- [ ] Security headers configured
- [ ] Monitoring and alerting set up
- [ ] Backup strategy in place
- [ ] Incident response plan documented

---

## Support

- **Documentation:** [README.md](README.md)
- **Security:** [SECURITY.md](SECURITY.md)
- **Contributing:** [CONTRIBUTING.md](CONTRIBUTING.md)
- **Issues:** [GitHub Issues](https://github.com/yourusername/agentops-ai-platform/issues)

---

Last updated: February 24, 2026
