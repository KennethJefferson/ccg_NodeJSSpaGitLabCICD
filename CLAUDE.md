# Claude AI Assistant Instructions

## Project Overview

This is a **Node.js Single Page Application** with a complete **GitLab CI/CD pipeline** for deployment to **AWS EKS**. The project demonstrates DevOps best practices including:

- Express.js web server
- Jest unit testing
- SonarQube code quality analysis
- Docker containerization
- Kubernetes deployment
- GitLab shared runners

## Tech Stack

- **Runtime**: Node.js 16+
- **Framework**: Express.js 4.18
- **Testing**: Jest 29, Supertest 6
- **CI/CD**: GitLab CI with shared runners
- **Code Quality**: SonarQube
- **Container**: Docker 20
- **Orchestration**: Kubernetes / AWS EKS
- **Cloud**: AWS (EKS, EC2, IAM)

## Key Files

| File | Purpose |
|------|---------|
| `src/app.js` | Main Express application |
| `public/index.html` | SPA frontend |
| `test/app.test.js` | Jest test suite |
| `.gitlab-ci.yml` | CI/CD pipeline configuration |
| `Dockerfile` | Container build instructions |
| `k8s/application.yaml` | Kubernetes deployment & service |
| `sonar-project.properties` | SonarQube configuration |

## Pipeline Stages

1. **build** - `npm install` dependencies
2. **test** - Jest tests + GitLab SAST
3. **sonar** - SonarQube analysis
4. **package** - Docker build & push
5. **deploy** - kubectl apply to EKS

## Important Commands

```bash
# Local development
npm install           # Install dependencies
npm start             # Start server (port 3000)
npm test              # Run tests with coverage

# Docker
docker build -t nodejs-spa .
docker run -p 3000:3000 nodejs-spa

# Kubernetes
kubectl apply -f k8s/application.yaml
kubectl get pods -l app=nodejs-spa
kubectl get svc nodejs-spa-service
```

## Required CI/CD Variables

These must be set in GitLab Settings → CI/CD → Variables:

- `DOCKER_HUB_USERNAME`
- `DOCKER_HUB_PASSWORD`
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_DEFAULT_REGION`
- `EKS_CLUSTER_NAME`
- `SONAR_TOKEN`
- `SONAR_HOST_URL`

## API Endpoints

- `GET /` - Main SPA page
- `GET /health` - Health check (K8s probes)
- `GET /api/info` - Application info
- `GET /api/status` - Server status
- `GET /api/calculate/:op/:a/:b` - Calculator (add/subtract/multiply/divide)

## When Making Changes

1. **Adding new dependencies**: Update `package.json`, rebuild Docker image
2. **Modifying API**: Add corresponding tests in `test/app.test.js`
3. **Changing Kubernetes config**: Update `k8s/application.yaml`
4. **Updating CI/CD**: Modify `.gitlab-ci.yml` and test pipeline

## Common Modifications

### Add a new API endpoint
1. Add route in `src/app.js`
2. Add tests in `test/app.test.js`
3. Document in README.md

### Change Kubernetes replicas
Edit `k8s/application.yaml`:
```yaml
spec:
  replicas: 5  # Change from 3
```

### Add environment variable
1. Add to `.env.example`
2. Add to GitLab CI/CD variables
3. Reference in `Dockerfile` or `k8s/application.yaml`

## Testing Requirements

- Maintain minimum 70% code coverage
- All API endpoints must have tests
- Run `npm test` before committing
- Pipeline SAST must pass

## Security Notes

- Never commit `.env` files
- Use GitLab masked variables for secrets
- Docker image shouldn't contain dev dependencies
- SonarQube should pass quality gate
