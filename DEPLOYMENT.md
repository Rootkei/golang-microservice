# Deployment Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [AWS Setup](#aws-setup)
3. [Deploy with ECS](#deploy-with-ecs)
4. [Deploy with EKS](#deploy-with-eks)
5. [CI/CD Setup](#cicd-setup)
6. [Monitoring](#monitoring)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Tools
- AWS CLI configured with credentials
- Terraform >= 1.6
- Docker
- kubectl (for EKS)
- Helm 3.x (for EKS)
- Git

### AWS Permissions
Ensure your AWS user/role has permissions for:
- VPC, Subnets, Security Groups
- ECS, ECR
- EKS (if using Kubernetes)
- RDS
- S3
- IAM
- CloudWatch
- Application Load Balancer

## AWS Setup

### 1. Create S3 Backend for Terraform State

```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://your-terraform-state-bucket --region ap-southeast-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-southeast-1
```

### 2. Configure Terraform Backend

Edit `terraform/main.tf` and uncomment the backend configuration:

```hcl
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "user-service/terraform.tfstate"
  region         = "ap-southeast-1"
  dynamodb_table = "terraform-state-lock"
  encrypt        = true
}
```

## Deploy with ECS

### Step 1: Build and Push Docker Image

```bash
# Login to ECR
aws ecr get-login-password --region ap-southeast-1 | \
  docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.ap-southeast-1.amazonaws.com

# Build image
docker build -t user-service:latest .

# Tag image
docker tag user-service:latest <ECR_REPOSITORY_URL>:latest

# Push image
docker push <ECR_REPOSITORY_URL>:latest
```

### Step 2: Deploy Infrastructure with Terraform

```bash
cd terraform

# Initialize Terraform
terraform init

# Create tfvars file
cp environments/dev/terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
# - container_image: Your ECR repository URL
# - db_password: Secure database password

# Plan deployment
terraform plan

# Apply infrastructure
terraform apply
```

### Step 3: Verify Deployment

```bash
# Get ALB DNS name
terraform output alb_dns_name

# Test health endpoint
curl http://<ALB_DNS_NAME>/health

# Test API
curl http://<ALB_DNS_NAME>/api/v1/users
```

## Deploy with EKS

### Step 1: Enable EKS in Terraform

Edit `terraform.tfvars`:
```hcl
enable_eks = true
```

Apply Terraform:
```bash
terraform apply
```

### Step 2: Configure kubectl

```bash
# Update kubeconfig
aws eks update-kubeconfig \
  --region ap-southeast-1 \
  --name user-service-prod-cluster

# Verify connection
kubectl get nodes
```

### Step 3: Install AWS Load Balancer Controller

```bash
# Create IAM OIDC provider
eksctl utils associate-iam-oidc-provider \
  --region ap-southeast-1 \
  --cluster user-service-prod-cluster \
  --approve

# Install AWS Load Balancer Controller
helm repo add eks https://aws.github.io/eks-charts
helm repo update

helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=user-service-prod-cluster \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
```

### Step 4: Deploy Application with Helm

```bash
# Update values
cd helm/user-service

# Install
helm install user-service . \
  --namespace user-service \
  --create-namespace \
  --set image.repository=<ECR_REPOSITORY_URL> \
  --set image.tag=latest \
  --set secrets.dbHost=<RDS_ENDPOINT> \
  --set secrets.dbPassword=<DB_PASSWORD>

# Check deployment
kubectl get pods -n user-service
kubectl get svc -n user-service
kubectl get ingress -n user-service
```

### Step 5: Install ArgoCD (Optional - for GitOps)

```bash
# Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Install Argo Rollouts
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml

# Get ArgoCD password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Port forward to access UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Apply ArgoCD application
kubectl apply -f argocd/application.yaml
```

## CI/CD Setup

### GitHub Secrets Configuration

Add these secrets to your GitHub repository:

```
AWS_ACCESS_KEY_ID          # AWS access key
AWS_SECRET_ACCESS_KEY      # AWS secret key
ECR_REPOSITORY_URL         # Full ECR repository URL
DB_HOST                    # RDS endpoint
DB_PASSWORD                # Database password
```

### Workflows

1. **CI Pipeline** (`.github/workflows/ci.yml`)
   - Triggers on: Push to main/develop, Pull Requests
   - Actions: Lint, Test, Build, Security Scan

2. **ECS Deployment** (`.github/workflows/deploy-ecs.yml`)
   - Triggers on: Push to main, Tags
   - Actions: Build image, Push to ECR, Update ECS service

3. **EKS Deployment** (`.github/workflows/deploy-eks.yml`)
   - Triggers on: Manual dispatch
   - Options: Rolling, Blue/Green, Canary
   - Actions: Build image, Deploy with Helm

4. **Terraform** (`.github/workflows/terraform.yml`)
   - Triggers on: Terraform file changes, Manual dispatch
   - Actions: Plan, Apply, Destroy

## Monitoring

### CloudWatch Logs

```bash
# View ECS logs
aws logs tail /ecs/user-service-production --follow

# View specific log stream
aws logs get-log-events \
  --log-group-name /ecs/user-service-production \
  --log-stream-name <stream-name>
```

### Prometheus Metrics

Access metrics at:
```
http://<ALB_DNS_NAME>/metrics
```

### CloudWatch Alarms

Create alarms for:
- High CPU utilization (>80%)
- High memory utilization (>80%)
- HTTP 5xx errors
- Database connection failures

## Troubleshooting

### ECS Service Not Starting

```bash
# Check service events
aws ecs describe-services \
  --cluster user-service-prod-cluster \
  --services user-service-prod-service

# Check task logs
aws logs tail /ecs/user-service-production --follow
```

### EKS Pods CrashLooping

```bash
# Check pod status
kubectl get pods -n user-service

# View pod logs
kubectl logs <pod-name> -n user-service

# Describe pod for events
kubectl describe pod <pod-name> -n user-service

# Check secrets and configmaps
kubectl get secrets -n user-service
kubectl get configmaps -n user-service
```

### Database Connection Issues

1. Verify security group allows traffic from ECS/EKS
2. Check RDS endpoint is correct
3. Verify database credentials
4. Ensure RDS is in the same VPC

```bash
# Test database connectivity from pod
kubectl run -it --rm debug --image=postgres:15-alpine --restart=Never -n user-service -- \
  psql -h <RDS_ENDPOINT> -U dbadmin -d userdb
```

### Terraform State Lock

If Terraform state is locked:

```bash
# Force unlock (use with caution)
terraform force-unlock <LOCK_ID>

# Or delete from DynamoDB
aws dynamodb delete-item \
  --table-name terraform-state-lock \
  --key '{"LockID":{"S":"<LOCK_ID>"}}'
```

## Rollback Procedures

### ECS Rollback

```bash
# List task definitions
aws ecs list-task-definitions --family-prefix user-service

# Update service to previous task definition
aws ecs update-service \
  --cluster user-service-prod-cluster \
  --service user-service-prod-service \
  --task-definition user-service-prod:PREVIOUS_REVISION
```

### EKS Rollback with Helm

```bash
# List releases
helm list -n user-service

# Rollback to previous release
helm rollback user-service -n user-service

# Rollback to specific revision
helm rollback user-service 2 -n user-service
```

### ArgoCD Rollback

```bash
# Rollback to previous version
kubectl argo rollouts undo user-service -n user-service

# Rollback to specific revision
kubectl argo rollouts undo user-service --to-revision=3 -n user-service
```

## Best Practices

1. **Always test in dev/staging first**
2. **Use Blue/Green or Canary for production**
3. **Monitor metrics during deployment**
4. **Keep Terraform state in S3 with locking**
5. **Use secrets manager for sensitive data**
6. **Enable auto-scaling for production**
7. **Set up CloudWatch alarms**
8. **Regular backup of RDS**
9. **Use IAM roles instead of access keys**
10. **Enable VPC Flow Logs for security**

## Cost Optimization

- Use Fargate Spot for non-critical workloads
- Enable RDS auto-scaling storage
- Use S3 lifecycle policies
- Implement auto-scaling based on metrics
- Use Reserved Instances for predictable workloads
- Clean up unused resources regularly

---

For additional help, refer to:
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Helm Documentation](https://helm.sh/docs/)
