# Node.js SPA with GitLab CI/CD Pipeline

A production-ready Node.js Single Page Application demonstrating a complete GitLab CI/CD pipeline with build, test, SonarQube analysis, Docker containerization, and Kubernetes deployment to AWS EKS using shared runners.

## Features

- **Express.js Server** - Fast, minimalist web framework
- **Jest Testing** - Unit tests with coverage reporting
- **SonarQube Integration** - Code quality and security analysis
- **Docker Containerization** - Production-ready Docker image
- **Kubernetes Deployment** - AWS EKS deployment with LoadBalancer
- **GitLab Shared Runners** - No self-hosted runner management required

## Project Structure

```
Project_NodeJSSpaGitLabCICD/
├── public/                 # Static files
│   └── index.html          # Main SPA page
├── src/                    # Source code
│   └── app.js              # Express application
├── test/                   # Test files
│   └── app.test.js         # Jest test suite
├── k8s/                    # Kubernetes manifests
│   └── application.yaml    # Deployment & Service
├── .gitlab-ci.yml          # GitLab CI/CD pipeline
├── Dockerfile              # Docker build configuration
├── sonar-project.properties # SonarQube configuration
├── jest.config.js          # Jest configuration
├── package.json            # Dependencies
└── README.md               # This file
```

## Quick Start

### Prerequisites

- Node.js 16+ installed
- npm package manager
- Docker (for containerization)
- GitLab account (for CI/CD)
- AWS account (for EKS deployment)

### Local Development

1. **Clone the repository**
   ```bash
   git clone https://gitlab.com/your-username/nodejs-spa-project.git
   cd nodejs-spa-project
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Run the application**
   ```bash
   npm start
   ```

4. **Access the application**
   Open http://localhost:3000 in your browser

5. **Run tests**
   ```bash
   npm test
   ```

## CI/CD Pipeline Stages

### 1. Build Stage
Installs all npm dependencies from `package.json`.

```yaml
build_job:
  stage: build
  script:
    - npm install
```

### 2. Test Stage
Runs Jest unit tests and GitLab SAST security scanning.

```yaml
test_job:
  stage: test
  script:
    - npm test
```

### 3. SonarQube Stage
Performs code quality analysis using SonarQube.

```yaml
sonarqube_analysis:
  stage: sonar
  image: sonarsource/sonar-scanner-cli:latest
  script:
    - sonar-scanner
```

### 4. Package Stage
Builds and pushes Docker image to Docker Hub.

```yaml
package_docker:
  stage: package
  image: docker:20.10.16
  services:
    - docker:20.10.16-dind
  script:
    - docker build -t $DOCKER_IMAGE:latest .
    - docker push $DOCKER_IMAGE:latest
```

### 5. Deploy Stage
Deploys to AWS EKS cluster using kubectl.

```yaml
deploy_job:
  stage: deploy
  image: amazon/aws-cli:latest
  script:
    - aws eks update-kubeconfig --name $EKS_CLUSTER_NAME
    - kubectl apply -f k8s/application.yaml
```

## GitLab CI/CD Variables

Configure these variables in GitLab Settings > CI/CD > Variables:

| Variable | Description | Protected | Masked |
|----------|-------------|-----------|--------|
| `DOCKER_HUB_USERNAME` | Docker Hub username | No | No |
| `DOCKER_HUB_PASSWORD` | Docker Hub password/token | No | Yes |
| `AWS_ACCESS_KEY_ID` | AWS IAM access key | No | No |
| `AWS_SECRET_ACCESS_KEY` | AWS IAM secret key | No | Yes |
| `AWS_DEFAULT_REGION` | AWS region (e.g., us-east-1) | No | No |
| `EKS_CLUSTER_NAME` | Name of EKS cluster | No | No |
| `SONAR_TOKEN` | SonarQube authentication token | No | Yes |
| `SONAR_HOST_URL` | SonarQube server URL | No | No |

## Infrastructure Setup

### SonarQube Server Setup

1. **Launch EC2 Instance** (t3.medium recommended)
2. **Install Java JDK**
   ```bash
   sudo yum install java-11-amazon-corretto-devel -y
   ```
3. **Create SonarQube user**
   ```bash
   sudo useradd sonarqube
   sudo passwd sonarqube
   ```
4. **Download and configure SonarQube**
   ```bash
   wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-9.x.zip
   unzip sonarqube-*.zip -d /opt
   chown -R sonarqube:sonarqube /opt/sonarqube-*
   ```
5. **Start SonarQube**
   ```bash
   su - sonarqube
   /opt/sonarqube-*/bin/linux-x86-64/sonar.sh start
   ```
6. **Access at** http://your-server:9000 (default: admin/admin)

### AWS EKS Cluster Setup

1. **Create EKS Cluster**
   ```bash
   aws eks create-cluster \
     --name nodejs-cluster \
     --role-arn arn:aws:iam::ACCOUNT_ID:role/EKSClusterRole \
     --resources-vpc-config subnetIds=subnet-xxx,securityGroupIds=sg-xxx
   ```

2. **Create Node Group**
   ```bash
   aws eks create-nodegroup \
     --cluster-name nodejs-cluster \
     --nodegroup-name nodejs-nodes \
     --node-role arn:aws:iam::ACCOUNT_ID:role/EKSNodeRole \
     --subnets subnet-xxx subnet-yyy \
     --instance-types t3.medium
   ```

3. **Update kubeconfig**
   ```bash
   aws eks update-kubeconfig --name nodejs-cluster --region us-east-1
   ```

## Docker Commands

### Build Image Locally
```bash
docker build -t nodejs-spa-project:latest .
```

### Run Container Locally
```bash
docker run -p 3000:3000 nodejs-spa-project:latest
```

### Push to Docker Hub
```bash
docker login
docker tag nodejs-spa-project:latest username/nodejs-spa-project:latest
docker push username/nodejs-spa-project:latest
```

## Kubernetes Commands

### Apply Deployment
```bash
kubectl apply -f k8s/application.yaml
```

### Check Status
```bash
kubectl get pods -l app=nodejs-spa
kubectl get services -l app=nodejs-spa
kubectl get deployments
```

### View Logs
```bash
kubectl logs -f deployment/nodejs-spa-deployment
```

### Scale Deployment
```bash
kubectl scale deployment nodejs-spa-deployment --replicas=5
```

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Main SPA page |
| `/health` | GET | Health check for K8s probes |
| `/api/info` | GET | Application information |
| `/api/status` | GET | Server status |
| `/api/calculate/:op/:a/:b` | GET | Calculator operations |

## Troubleshooting

### Pipeline Fails at Build Stage
- Check `package.json` syntax
- Verify Node.js version compatibility

### Docker Build Fails
- Ensure Dockerfile syntax is correct
- Check for missing files in `.dockerignore`

### SonarQube Analysis Fails
- Verify `SONAR_TOKEN` and `SONAR_HOST_URL` variables
- Check SonarQube server is running
- Ensure `sonar-project.properties` is configured

### EKS Deployment Fails
- Verify AWS credentials and permissions
- Check cluster name matches
- Ensure kubectl can connect to cluster

## License

MIT License - See LICENSE file for details

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Author

Generated from GitLab SPA Project course transcripts.
