# Golang Microservice - Production-Ready User Management API

[![CI](https://github.com/yourusername/golang-microservice/workflows/CI/badge.svg)](https://github.com/yourusername/golang-microservice/actions)
[![Go Report Card](https://goreportcard.com/badge/github.com/yourusername/golang-microservice)](https://goreportcard.com/report/github.com/yourusername/golang-microservice)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A production-ready microservice built with Golang, designed for deployment on AWS with complete infrastructure as code, CI/CD pipelines, and advanced deployment strategies.

## 🎯 Features

### Core Microservice
- ✅ **RESTful API** with Gin framework
- ✅ **PostgreSQL** database with GORM
- ✅ **Structured JSON logging** with Zap
- ✅ **Graceful shutdown** with configurable timeout
- ✅ **Health checks** (liveness, readiness, startup)
- ✅ **Prometheus metrics** endpoint
- ✅ **Environment-based configuration**
- ✅ **Stateless design** for horizontal scaling

### Infrastructure & Deployment
- ☁️ **AWS Infrastructure** (VPC, EC2, ECS, RDS, S3, ALB, EKS)
- 🏗️ **Terraform** for Infrastructure as Code
- 🐳 **Docker** with multi-stage builds
- ☸️ **Kubernetes** manifests and Helm charts
- 🔄 **ArgoCD** for GitOps deployment
- 📊 **CloudWatch** integration for logs and metrics

### CI/CD & Deployment Strategies
- ⚙️ **GitHub Actions** pipelines
- 🔵🟢 **Blue/Green deployment**
- 🐤 **Canary releases**
- 🔒 **Security scanning** with Trivy
- 🧪 **Automated testing** and linting

## 📋 Table of Contents

- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [API Documentation](#api-documentation)
- [Local Development](#local-development)
- [Deployment](#deployment)
- [Monitoring & Observability](#monitoring--observability)
- [Project Structure](#project-structure)

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Internet                             │
└────────────────────────┬────────────────────────────────────┘
                         │
                    ┌────▼────┐
                    │   ALB   │
                    └────┬────┘
                         │
        ┌────────────────┼────────────────┐
        │                │                │
   ┌────▼────┐      ┌────▼────┐     ┌────▼────┐
   │ ECS/EKS │      │ ECS/EKS │     │ ECS/EKS │
   │  Task   │      │  Task   │     │  Task   │
   └────┬────┘      └────┬────┘     └────┬────┘
        │                │                │
        └────────────────┼────────────────┘
                         │
                    ┌────▼────┐
                    │   RDS   │
                    │PostgreSQL│
                    └─────────┘
```

### Technology Stack

| Category | Technologies |
|----------|-------------|
| **Language** | Go 1.21+ |
| **Framework** | Gin (HTTP), GORM (ORM) |
| **Database** | PostgreSQL 15 |
| **Container** | Docker, Multi-stage builds |
| **Orchestration** | Kubernetes (EKS), ECS Fargate |
| **IaC** | Terraform |
| **CI/CD** | GitHub Actions, ArgoCD |
| **Monitoring** | Prometheus, CloudWatch |
| **Cloud** | AWS (VPC, EC2, ECS, EKS, RDS, S3, ALB) |

## 🔧 Prerequisites

- **Go** 1.21 or higher
- **Docker** and Docker Compose
- **Terraform** 1.6+
- **kubectl** (for Kubernetes)
- **Helm** 3.x (for Kubernetes deployments)
- **AWS CLI** configured with appropriate credentials
- **PostgreSQL** (for local development)

## 🚀 Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/yourusername/golang-microservice.git
cd golang-microservice
```

### 2. Run with Docker Compose (Recommended for local testing)

```bash
# Copy environment file
cp .env.example .env

# Start services
docker-compose up -d

# Check logs
docker-compose logs -f api
```

The API will be available at `http://localhost:8080`

### 3. Run locally

```bash
# Install dependencies
go mod download

# Run PostgreSQL (or use Docker)
docker run -d -p 5432:5432 -e POSTGRES_PASSWORD=postgres postgres:15-alpine

# Set environment variables
export DB_HOST=localhost
export DB_PASSWORD=postgres

# Run the application
go run cmd/api/main.go
```

## 📚 API Documentation

### Base URL
```
http://localhost:8080/api/v1
```

### Endpoints

#### Health Checks
- `GET /health` - General health check
- `GET /ready` - Readiness probe
- `GET /live` - Liveness probe
- `GET /metrics` - Prometheus metrics

#### User Management

**Create User**
```bash
POST /api/v1/users
Content-Type: application/json

{
  "email": "user@example.com",
  "name": "John Doe",
  "age": 30,
  "active": true
}
```

**Get User**
```bash
GET /api/v1/users/:id
```

**List Users**
```bash
GET /api/v1/users?limit=10&offset=0
```

**Update User**
```bash
PUT /api/v1/users/:id
Content-Type: application/json

{
  "name": "Jane Doe",
  "age": 31
}
```

**Delete User**
```bash
DELETE /api/v1/users/:id
```

### Example Requests

```bash
# Create a user
curl -X POST http://localhost:8080/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","name":"Test User","age":25}'

# Get all users
curl http://localhost:8080/api/v1/users

# Health check
curl http://localhost:8080/health
```

## 💻 Local Development

### Using Makefile

```bash
# Show available commands
make help

# Install dependencies
make deps

# Run tests
make test

# Build binary
make build

# Run locally
make run

# Run with Docker Compose
make docker-run

# View logs
make docker-logs

# Stop containers
make docker-stop
```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `SERVER_PORT` | HTTP server port | `8080` |
| `ENVIRONMENT` | Environment name | `development` |
| `DB_HOST` | Database host | `localhost` |
| `DB_PORT` | Database port | `5432` |
| `DB_USER` | Database user | `postgres` |
| `DB_PASSWORD` | Database password | `postgres` |
| `DB_NAME` | Database name | `userdb` |
| `LOG_LEVEL` | Log level (debug/info/warn/error) | `info` |
| `LOG_FORMAT` | Log format (json/text) | `json` |

## 🚢 Deployment

### Option 1: Deploy to AWS ECS with Terraform

```bash
cd terraform

# Initialize Terraform
terraform init

# Plan infrastructure
terraform plan \
  -var="environment=production" \
  -var="container_image=<YOUR_ECR_URL>:latest" \
  -var="db_password=<SECURE_PASSWORD>"

# Apply infrastructure
terraform apply \
  -var="environment=production" \
  -var="container_image=<YOUR_ECR_URL>:latest" \
  -var="db_password=<SECURE_PASSWORD>"
```

### Option 2: Deploy to AWS EKS with Helm

```bash
# Update kubeconfig
aws eks update-kubeconfig --region ap-southeast-1 --name user-service-prod-cluster

# Install with Helm
helm install user-service ./helm/user-service \
  --namespace user-service \
  --create-namespace \
  --set image.repository=<YOUR_ECR_URL> \
  --set image.tag=latest \
  --set secrets.dbHost=<RDS_ENDPOINT> \
  --set secrets.dbPassword=<DB_PASSWORD>
```

### Option 3: GitOps with ArgoCD

```bash
# Install ArgoCD application
kubectl apply -f argocd/application.yaml

# For Blue/Green deployment
kubectl apply -f argocd/rollout-bluegreen.yaml

# For Canary deployment
kubectl apply -f argocd/rollout-canary.yaml
```

## 📊 Monitoring & Observability

### CloudWatch Logs

Logs are automatically sent to CloudWatch:
- Log Group: `/ecs/user-service-{environment}`
- Structured JSON format
- Retention: 7 days

### Prometheus Metrics

Available at `/metrics` endpoint:
- `http_requests_total` - Total HTTP requests
- `http_request_duration_seconds` - Request duration histogram
- Standard Go runtime metrics

### Health Checks

- **Liveness**: `/live` - Checks if application is running
- **Readiness**: `/ready` - Checks if application can serve traffic
- **Health**: `/health` - Comprehensive health check including database

## 📁 Project Structure

```
golang-microservice/
├── cmd/
│   └── api/              # Application entrypoint
├── internal/             # Private application code
│   ├── handlers/         # HTTP handlers
│   ├── models/          # Data models
│   ├── repository/      # Database layer
│   └── service/         # Business logic
├── pkg/                 # Public libraries
│   ├── database/        # Database utilities
│   └── logger/          # Logging utilities
├── config/              # Configuration
├── terraform/           # Infrastructure as Code
│   ├── modules/         # Terraform modules
│   │   ├── vpc/
│   │   ├── ecs/
│   │   ├── eks/
│   │   ├── rds/
│   │   ├── ecr/
│   │   └── s3/
│   └── environments/    # Environment configs
├── k8s/                 # Kubernetes manifests
│   ├── base/
│   └── overlays/
├── helm/                # Helm charts
│   └── user-service/
├── argocd/              # ArgoCD configurations
├── .github/workflows/   # CI/CD pipelines
├── Dockerfile           # Multi-stage Docker build
├── docker-compose.yml   # Local development
├── Makefile            # Development commands
└── README.md
```

## 🔐 Security

- ✅ Multi-stage Docker builds for minimal attack surface
- ✅ Security scanning with Trivy
- ✅ Secrets management via AWS Secrets Manager (recommended)
- ✅ IAM roles for service accounts (IRSA)
- ✅ VPC with private subnets for services
- ✅ RDS encryption at rest
- ✅ HTTPS/TLS termination at ALB

## 🧪 Testing

```bash
# Run all tests
make test

# Run tests with coverage
go test -v -race -coverprofile=coverage.out ./...

# View coverage report
go tool cover -html=coverage.out
```

## 📝 CI/CD Workflows

### Continuous Integration
- Linting with golangci-lint
- Unit tests with race detection
- Docker image build
- Security scanning

### Continuous Deployment
- **ECS**: Automated deployment on main branch
- **EKS**: Manual trigger with deployment strategy selection
- **Terraform**: Infrastructure changes via PR or manual trigger

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- [Gin Web Framework](https://github.com/gin-gonic/gin)
- [GORM](https://gorm.io/)
- [Zap Logger](https://github.com/uber-go/zap)
- [Terraform AWS Modules](https://github.com/terraform-aws-modules)

## 📞 Support

For issues and questions:
- Open an issue on GitHub
- Email: your.email@example.com

---

**Built with ❤️ using Golang and AWS**
