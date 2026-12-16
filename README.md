# Wisecow Application – Docker, Kubernetes & DevOps

## Project Overview

This project containerizes and deploys the Wisecow application using Docker and Kubernetes. It includes secure HTTPS communication through TLS, automated Docker image publishing using GitHub Actions, and Bash scripts for system and application health monitoring.

## Application

Wisecow is a simple web application that displays random cow wisdom using `fortune` and `cowsay`.

- Application port: `4499`
- Base image: Ubuntu 22.04
- Container runtime: Docker
- Orchestration: Kubernetes

## Prerequisites

- Docker Desktop
- Kubernetes enabled in Docker Desktop
- kubectl
- Git
- GitHub account

## 1. Docker Containerization

A Dockerfile is provided to install the required dependencies and package the Wisecow application.

### Build the Docker image

```bash
docker build -t wisecow:1.0 .
```

### Run the container

```bash
docker run -d --name wisecow-test -p 4499:4499 wisecow:1.0
```

### Test the application

Open:

```text
http://localhost:4499
```

## 2. Kubernetes Deployment

Kubernetes manifests are available in the `k8s/` directory.

- `wisecow.yaml` – Defines the Deployment and NodePort Service.
- `wisecow-ingress.yaml` – Defines Ingress routing and TLS configuration.

### Deploy the application

```bash
kubectl apply -f k8s/wisecow.yaml
```

### Verify deployment

```bash
kubectl get pods
kubectl get deployments
kubectl get services
```

### Access the application using port forwarding

```bash
kubectl port-forward service/wisecow-service 8080:4499
```

Open:

```text
http://localhost:8080
```

## 3. Ingress and TLS Configuration
### Install NGINX Ingress Controller

```powershell
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.14.1/deploy/static/provider/cloud/deploy.yaml
```

NGINX Ingress Controller is used to route external HTTP/HTTPS traffic to the Wisecow Service.

A Kubernetes TLS Secret named `wisecow-tls` stores the TLS certificate and private key.

### Generate a self-signed TLS certificate

The following command uses an Alpine Docker container with OpenSSL:

```powershell
docker run --rm -v "$($PWD.Path):/certs" alpine:3.20 sh -c "apk add --no-cache openssl && openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /certs/tls.key -out /certs/tls.crt -subj '/CN=wisecow.local' -addext 'subjectAltName=DNS:wisecow.local'"
```

### Create the Kubernetes TLS Secret

```bash
kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key
```

### Apply the Ingress manifest

```bash
kubectl apply -f k8s/wisecow-ingress.yaml
```

### Configure local hostname

Add the following entry to the Windows hosts file:

```text
127.0.0.1 wisecow.local
```

Hosts file location:

```text
C:\Windows\System32\drivers\etc\hosts
```

### Test HTTPS

```bash
curl -k https://wisecow.local
```

HTTP requests are redirected to HTTPS.

**Note:** The certificate is self-signed and intended for local testing. Browsers and clients will not automatically trust it. Public HTTPS deployment requires a trusted certificate and a publicly accessible domain.

## 4. GitHub Actions – Continuous Integration

A GitHub Actions workflow is configured at:

```text
.github/workflows/docker-publish.yml
```

The workflow:

1. Runs when changes are pushed to the `main` branch.
2. Checks out the repository.
3. Sets up Docker Buildx.
4. Authenticates with GitHub Container Registry (GHCR).
5. Builds the Docker image.
6. Publishes the image with `latest` and commit SHA tags.

### Published Docker image

```text
ghcr.io/kilaruharshini-lab/wisecow:latest
```

Pull command:

```bash
docker pull ghcr.io/kilaruharshini-lab/wisecow:latest
```

The GitHub Actions build and image publishing workflow has been tested successfully.

## 5. System Health Monitoring Script

File:

```text
scripts/system_health.sh
```

This script monitors:

- CPU usage
- Memory usage
- Disk usage
- Running process count

It compares the measured values against configured thresholds and displays warning messages when a threshold is exceeded.

Health reports and alerts are appended to:

```text
system_health.log
```

### Run the script

```bash
chmod +x scripts/system_health.sh
./scripts/system_health.sh
```

Dependencies:

```bash
sudo apt-get update
sudo apt-get install -y procps bc
```

## 6. Application Health Checker

File:

```text
scripts/app_health_check.sh
```

This script checks the Wisecow application's HTTP response.

- HTTP 200: Application is UP.
- Other responses or connection failures: Application is DOWN.

The check result, URL, HTTP status code, and timestamp are recorded in:

```text
app_health.log
```

### Run the script

```bash
chmod +x scripts/app_health_check.sh
./scripts/app_health_check.sh
```

Dependency:

```bash
sudo apt-get install -y curl
```

The script currently checks the Docker-hosted application at:

```text
http://host.docker.internal:4499
```

Run it inside a Docker container that can reach the host application.

## Repository Structure

```text
wisecow-source/
│
├── .github/
│   └── workflows/
│       └── docker-publish.yml
│
├── k8s/
│   ├── wisecow.yaml
│   └── wisecow-ingress.yaml
│
├── scripts/
│   ├── system_health.sh
│   └── app_health_check.sh
│
├── .dockerignore
├── .gitignore
├── Dockerfile
├── README.md
└── wisecow.sh
```

## Security Considerations

- TLS private key and certificate files are excluded from Git using `.gitignore`.
- Log files are excluded from Git.
- Kubernetes TLS credentials are stored in a Kubernetes Secret.
- GitHub Actions uses the built-in `GITHUB_TOKEN` to publish images to GHCR.

## Project Status

- [x] Docker image created and tested.
- [x] Wisecow container tested.
- [x] Kubernetes Deployment and Service configured.
- [x] NGINX Ingress Controller configured.
- [x] TLS Secret and HTTPS access tested locally.
- [x] HTTP-to-HTTPS redirection verified.
- [x] GitHub Actions workflow builds and publishes Docker images.
- [x] System health monitoring script implemented and tested.
- [x] Application health checker implemented and tested.

**Deployment environment:** Docker Desktop Kubernetes (local development environment).

**Continuous Deployment:** Automated deployment to a remote Kubernetes cluster is not configured. The GitHub Actions workflow currently provides automated image build and publishing.

## Assessment Requirements

This repository contains the application, Dockerfile, Kubernetes manifests, GitHub Actions workflow, TLS configuration, and the two selected Bash monitoring scripts for the practical assessment.