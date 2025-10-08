# DevOps Internship Assessment - Next.js Containerization & Deployment

## Project Overview

This repository demonstrates the containerization and deployment of a Next.js application using Docker, GitHub Actions, GitHub Container Registry (GHCR), and Kubernetes (Minikube).

### Features

* Next.js application
* Dockerized with best practices
* CI/CD workflow using GitHub Actions
* Deployment on Kubernetes with health checks

---

## Repository Information

* **GitHub Username:** Saidevan8
* **Repository:** [devops-next](https://github.com/Saidevan8/devops-next)
* **GHCR Image URL:** `ghcr.io/saidevan8/devops-next:latest`

---

## Step-by-Step Process

### 1. Next.js Application Setup

1. Create a Next.js app using the starter template:

```bash
npx create-next-app@latest devops-next
cd devops-next
```

2. Run locally to verify:

```bash
npm run dev
```

Visit `http://localhost:3000` to see the application.

---

### 2. Dockerization

1. Create a `Dockerfile` in the project root:

```dockerfile
# Stage 1: Build
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

# Stage 2: Production
FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
RUN npm install --production
EXPOSE 3000
CMD ["npm", "start"]
```

2. Build and run locally:

```bash
docker build -t nextjs-app:local .
docker run -p 3000:3000 nextjs-app:local
```

3. Visit `http://localhost:3000` to verify the container.

**Best Practices Used:** Multi-stage build, lightweight `alpine` image, production dependencies only.

---

### 3. GitHub Actions Workflow

1. Create `.github/workflows/docker.yml`:

```yaml
name: Build & Push Docker Image

on:
  push:
    branches:
      - main

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
    - name: Checkout repo
      uses: actions/checkout@v3

    - name: Log in to GHCR
      uses: docker/login-action@v2
      with:
        registry: ghcr.io
        username: ${{ github.actor }}
        password: ${{ secrets.GITHUB_TOKEN }}

    - name: Build Docker image
      run: |
        docker build -t ghcr.io/saidevan8/devops-next:latest .
        docker tag ghcr.io/saidevan8/devops-next:latest ghcr.io/saidevan8/devops-next:${{ github.sha }}

    - name: Push Docker image
      run: |
        docker push ghcr.io/saidevan8/devops-next:latest
        docker push ghcr.io/saidevan8/devops-next:${{ github.sha }}
```

2. This workflow builds the Docker image on push to `main` and pushes it to GHCR with `latest` and commit SHA tags.

---

### 4. Kubernetes Deployment

1. Create `k8s/deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nextjs-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nextjs
  template:
    metadata:
      labels:
        app: nextjs
    spec:
      containers:
        - name: nextjs
          image: ghcr.io/saidevan8/devops-next:latest
          ports:
            - containerPort: 3000
          readinessProbe:
            httpGet:
              path: /
              port: 3000
            initialDelaySeconds: 5
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /
              port: 3000
            initialDelaySeconds: 15
            periodSeconds: 20
```

2. Create `k8s/service.yaml`:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nextjs-service
spec:
  selector:
    app: nextjs
  type: NodePort
  ports:
    - port: 3000
      targetPort: 3000
      nodePort: 30001
```

3. Apply manifests on Minikube:

```bash
minikube start
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

4. Access the app:

```bash
minikube service nextjs-service
```

---

### 5. Local Commands Summary

* **Run locally without Docker:**

```bash
npm run dev
```

* **Build Docker image:**

```bash
docker build -t nextjs-app:local .
```

* **Run Docker container:**

```bash
docker run -p 3000:3000 nextjs-app:local
```

* **Kubernetes Deployment:**

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
minikube service nextjs-service
```

---

### 6. Notes

* Ensure Docker image names are all **lowercase**.
* GHCR login is required to push/pull images.
* Health checks are configured using `readinessProbe` and `livenessProbe`.

---

### 7. References

* [Next.js Documentation](https://nextjs.org/docs)
* [Docker Official Docs](https://docs.docker.com/)
* [GitHub Actions for Docker](https://docs.github.com/en/actions/publishing-packages/publishing-docker-images)
* [Kubernetes Official Docs](https://kubernetes.io/docs/home/)

---

**End of README**
