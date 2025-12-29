# Usage Guide

This guide provides detailed instructions for using the Node.js SPA GitLab CI/CD project.

## Table of Contents

1. [Local Development](#local-development)
2. [Setting Up GitLab Repository](#setting-up-gitlab-repository)
3. [Configuring CI/CD Variables](#configuring-cicd-variables)
4. [Setting Up SonarQube](#setting-up-sonarqube)
5. [Setting Up AWS EKS](#setting-up-aws-eks)
6. [Running the Pipeline](#running-the-pipeline)
7. [Monitoring Deployments](#monitoring-deployments)

---

## Local Development

### Installing Dependencies

From a raw project (no `node_modules`):

```bash
# Navigate to project directory
cd Project_NodeJSSpaGitLabCICD

# Install dependencies
npm install express
npm install --save-dev jest supertest
```

From a complete project:

```bash
npm install
```

### Running Locally

```bash
# Start the server
npm start

# Or use nodemon for development (auto-restart)
npm run dev
```

The application will be available at `http://localhost:3000`.

### Running Tests

```bash
# Run all tests with coverage
npm test

# Run tests in watch mode
npm run test:watch
```

---

## Setting Up GitLab Repository

### 1. Create GitLab Project

1. Go to GitLab (https://gitlab.com)
2. Click "New Project" → "Create blank project"
3. Name: `nodejs-spa-project`
4. Visibility: Public or Private
5. Enable "Initialize repository with a README" (optional)
6. Click "Create project"

### 2. Push Code to GitLab

```bash
# Initialize git repository
git init

# Add all files
git add .

# Commit changes
git commit -m "Initial commit - Node.js SPA with CI/CD"

# Add GitLab remote
git remote add origin https://gitlab.com/your-username/nodejs-spa-project.git

# Set main branch
git branch -M main

# Push to GitLab (unprotect branch if needed)
git push -uf origin main
```

### 3. Unprotect Main Branch (if needed)

1. Go to Settings → Repository → Protected Branches
2. Click "Unprotect" next to `main` branch
3. This allows force push and pipeline triggers

---

## Configuring CI/CD Variables

### Navigate to Variables

1. Go to your GitLab project
2. Settings → CI/CD → Variables
3. Click "Add variable" for each

### Required Variables

| Variable | Value | Options |
|----------|-------|---------|
| `DOCKER_HUB_USERNAME` | Your Docker Hub username | Unprotect: ✓ |
| `DOCKER_HUB_PASSWORD` | Your Docker Hub token | Unprotect: ✓, Mask: ✓ |
| `AWS_ACCESS_KEY_ID` | Your AWS access key | Unprotect: ✓ |
| `AWS_SECRET_ACCESS_KEY` | Your AWS secret key | Unprotect: ✓, Mask: ✓ |
| `AWS_DEFAULT_REGION` | `us-east-1` | Unprotect: ✓ |
| `EKS_CLUSTER_NAME` | `nodejs-cluster` | Unprotect: ✓ |
| `SONAR_TOKEN` | Generated from SonarQube | Unprotect: ✓, Mask: ✓ |
| `SONAR_HOST_URL` | `http://your-sonar-server:9000` | Unprotect: ✓ |

### Creating Docker Hub Access Token

1. Go to https://hub.docker.com
2. Account Settings → Security → Access Tokens
3. Click "New Access Token"
4. Name: `gitlab-cicd`
5. Permissions: Read, Write, Delete
6. Copy and save the token

### Creating AWS IAM User

1. Go to AWS Console → IAM
2. Users → Add user
3. Username: `gitlab-eks-deployer`
4. Access type: Programmatic access
5. Attach policies:
   - `AmazonEKSClusterPolicy`
   - `AmazonEKSWorkerNodePolicy`
   - `AmazonEC2ContainerRegistryReadOnly`
6. Copy Access Key ID and Secret Access Key

---

## Setting Up SonarQube

### 1. Launch EC2 Instance

```bash
# Recommended: t3.medium with 8GB storage
# Security group: Allow ports 22 (SSH), 9000 (SonarQube)
```

### 2. Install Java

```bash
# Connect to EC2
ssh -i your-key.pem ec2-user@your-instance-ip

# Install Java
sudo yum install java-11-amazon-corretto-devel -y
java -version
```

### 3. Create SonarQube User

```bash
# Add user
sudo useradd sonarqube

# Set password
sudo passwd sonarqube

# Add to sudoers
sudo visudo
# Add line: sonarqube ALL=(ALL) NOPASSWD: ALL
```

### 4. Install SonarQube

```bash
# Download SonarQube
cd /opt
sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-9.9.3.79811.zip

# Unzip
sudo unzip sonarqube-*.zip

# Set ownership
sudo chown -R sonarqube:sonarqube sonarqube-*

# Switch to sonarqube user
su - sonarqube

# Start SonarQube
/opt/sonarqube-*/bin/linux-x86-64/sonar.sh start

# Check status
/opt/sonarqube-*/bin/linux-x86-64/sonar.sh status
```

### 5. Configure SonarQube

1. Access `http://your-ec2-ip:9000`
2. Login: admin / admin
3. Change password when prompted
4. Create project:
   - Select "GitLab" integration
   - Provide GitLab configuration URL
   - Generate personal access token from GitLab (User → Edit Profile → Access Tokens)
   - Save configuration

### 6. Generate SonarQube Token

1. In SonarQube: User → My Account → Security
2. Generate Token
3. Name: `gitlab-token`
4. Type: Global Analysis Token
5. No expiration (for convenience) or set expiration
6. Copy token and add to GitLab CI/CD variables

---

## Setting Up AWS EKS

### 1. Create EKS Cluster

Using AWS Console:
1. Go to EKS → Create cluster
2. Name: `nodejs-cluster`
3. Version: Latest stable
4. Select default VPC and subnets
5. Select or create security group (allow all traffic for testing)
6. Click Create

Or using CLI:
```bash
aws eks create-cluster \
  --name nodejs-cluster \
  --role-arn arn:aws:iam::ACCOUNT_ID:role/EKSClusterRole \
  --resources-vpc-config subnetIds=subnet-xxx,subnet-yyy,securityGroupIds=sg-xxx
```

### 2. Create Node Group

1. In EKS cluster → Compute → Add Node Group
2. Name: `nodejs-nodes`
3. Node IAM role: Create or select EKS Node Role
4. Instance type: t3.medium
5. Scaling: Min 2, Max 4, Desired 2
6. Click Create

### 3. Configure kubectl Access

```bash
# Update kubeconfig
aws eks update-kubeconfig --name nodejs-cluster --region us-east-1

# Verify connection
kubectl get nodes
kubectl get pods --all-namespaces
```

---

## Running the Pipeline

### Automatic Triggers

The pipeline runs automatically on:
- Push to `main` or `master` branch
- Merge requests

### Manual Deployment

The deploy stage requires manual trigger:
1. Go to CI/CD → Pipelines
2. Click on the pipeline
3. Click "Play" button on `deploy_job`

### Pipeline Stages Flow

```
build_job → test_job + sast → sonarqube_analysis → package_docker → deploy_job (manual)
```

### Viewing Pipeline Logs

1. Go to CI/CD → Pipelines
2. Click on pipeline number
3. Click on any job to see logs
4. Expand sections to see detailed output

---

## Monitoring Deployments

### Check Kubernetes Resources

```bash
# View pods
kubectl get pods -l app=nodejs-spa

# View services
kubectl get services -l app=nodejs-spa

# View deployment
kubectl get deployment nodejs-spa-deployment

# View pod logs
kubectl logs -f deployment/nodejs-spa-deployment
```

### Access the Application

1. Get LoadBalancer URL:
   ```bash
   kubectl get svc nodejs-spa-service
   ```
2. Copy EXTERNAL-IP
3. Access `http://EXTERNAL-IP` in browser

### Troubleshooting Commands

```bash
# Describe pod for errors
kubectl describe pod <pod-name>

# Check events
kubectl get events --sort-by='.lastTimestamp'

# Rollback deployment
kubectl rollout undo deployment/nodejs-spa-deployment

# Force pod restart
kubectl rollout restart deployment/nodejs-spa-deployment
```

---

## Best Practices

### Security
- Always use masked variables for secrets
- Rotate Docker Hub and AWS credentials regularly
- Use private repositories for sensitive projects

### Pipeline Optimization
- Use GitLab caching for `node_modules`
- Set `allow_failure: true` for non-critical stages
- Use manual triggers for production deployments

### Monitoring
- Set up alerts for failed pipelines
- Monitor EKS cluster health
- Review SonarQube quality gates regularly

---

## Common Issues and Solutions

### Issue: Pipeline stuck at build
**Solution**: Check if shared runners are available in Settings → CI/CD → Runners

### Issue: Docker push fails
**Solution**: Verify `DOCKER_HUB_USERNAME` and `DOCKER_HUB_PASSWORD` variables

### Issue: SonarQube connection timeout
**Solution**: Ensure EC2 security group allows port 9000 and instance has enough memory (t3.medium minimum)

### Issue: EKS deployment fails
**Solution**: Verify AWS credentials have correct IAM permissions for EKS

### Issue: Pods in CrashLoopBackOff
**Solution**: Check logs with `kubectl logs <pod-name>` and describe with `kubectl describe pod <pod-name>`
