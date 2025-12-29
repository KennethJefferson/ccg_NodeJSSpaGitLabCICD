# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-01-15

### Added

#### Application
- Express.js server with static file serving
- Health check endpoint (`/health`) for Kubernetes probes
- API endpoints for application info and status
- Calculator API for demonstration and testing
- Single Page Application with modern UI
- Real-time server status display on frontend

#### CI/CD Pipeline
- Complete GitLab CI/CD pipeline configuration
- Build stage with npm dependency installation
- Test stage with Jest unit tests
- SAST (Static Application Security Testing) integration
- SonarQube code quality analysis stage
- Docker build and push to Docker Hub
- Kubernetes deployment to AWS EKS
- GitLab shared runners support

#### Docker
- Production-ready Dockerfile
- Health check configuration
- Optimized layer caching with package.json
- .dockerignore for smaller images

#### Kubernetes
- Deployment manifest with 3 replicas
- LoadBalancer service for external access
- Liveness and readiness probes
- Resource limits and requests
- Horizontal Pod Autoscaler (optional)

#### Testing
- Jest test suite with 15+ test cases
- API endpoint tests
- Calculator operation tests
- Error handling tests
- Test coverage reporting

#### Documentation
- Comprehensive README with setup instructions
- Detailed USAGE guide
- Environment variable template
- SonarQube properties configuration

### Infrastructure Requirements
- Node.js 16+
- Docker 20+
- AWS EKS cluster
- SonarQube server (t3.medium EC2)
- GitLab account with shared runners

---

## [Unreleased]

### Planned
- Add Prometheus metrics endpoint
- Implement rate limiting
- Add API authentication
- Database integration (PostgreSQL)
- Multi-environment deployments (staging, production)
- Helm chart for Kubernetes deployment
- Terraform scripts for infrastructure provisioning
