[README.md](https://github.com/user-attachments/files/22688453/README.md)
# Wisecow DevOps Project

This repository contains the **Accuknox DevOps Trainee Practical Assessment** implementation for containerizing, deploying, and securing the [Wisecow application](https://github.com/nyrahul/wisecow) on Kubernetes, with automated CI/CD and monitoring scripts.

---

## 📌 Problem Statements Covered

- **PS1: Containerization and Deployment**
  - Dockerized Wisecow app (`Dockerfile`).
  - Kubernetes manifests (`k8s/`) for Deployment, Service, and Ingress with TLS.
  - GitHub Actions CI/CD workflow (`.github/workflows/ci-cd.yml`).
  - Automated build, push to GHCR, and Kubernetes deployment.

- **PS2: Automation Scripts**
  - `scripts/system_health_monitor.sh` — Linux system health monitoring.
  - `scripts/app_health_check.sh` — Application uptime and HTTP status checker.

- **PS3 (Optional / Extra): Zero-Trust Security**
  - `k8s/kubearmor-wisecow-policy.yaml` — KubeArmor zero-trust policy applied to Wisecow pods.

---

## 📂 Repository Structure

```
.
├── Dockerfile
├── wisecow.sh                # Application entrypoint (from original repo)
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   └── kubearmor-wisecow-policy.yaml   # Optional
├── scripts/
│   ├── system_health_monitor.sh
│   └── app_health_check.sh
└── .github/
    └── workflows/
        └── ci-cd.yml
```

---

## 🚀 Quickstart (Local Testing)

### 1. Build and Run the Docker Image
```bash
docker build -t wisecow:local .
docker run -p 4499:4499 wisecow:local
# Open http://localhost:4499
```

### 2. Start Kubernetes Cluster (Minikube)
```bash
minikube start --driver=docker
minikube addons enable ingress
```

### 3. Create TLS Secret (Self-signed for demo)
```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048   -subj "/CN=wisecow.local/O=wisecow"   -keyout wisecow.key -out wisecow.crt

kubectl create secret tls wisecow-tls   --cert=wisecow.crt --key=wisecow.key
```

### 4. Apply Manifests
```bash
kubectl apply -f k8s/
```

### 5. Update Hosts File
Add entry in `/etc/hosts`:
```
<minikube-ip> wisecow.local
```

Test with:
```bash
curl -k https://wisecow.local
```

---

## ⚙️ CI/CD Pipeline (GitHub Actions)

- Trigger: On push to `main`.
- Steps:
  1. Build and push Docker image to **GitHub Container Registry (GHCR)**.
  2. Deploy to Kubernetes cluster using `kubectl`.

### Required Repository Secrets
- `KUBECONFIG_DATA` — Base64 encoded kubeconfig for your cluster:
  ```bash
  cat ~/.kube/config | base64 -w0
  ```

---

## 🛠️ Automation Scripts (PS2)

### 1. System Health Monitor
`scripts/system_health_monitor.sh`
- Monitors CPU, memory, disk usage, and process count.
- Logs alerts to `/var/log/wisecow-system-monitor.log`.
- Add to cron:
  ```cron
  */5 * * * * /path/to/system_health_monitor.sh
  ```

### 2. Application Health Checker
`scripts/app_health_check.sh`
- Checks application uptime by HTTP status codes.
- Logs to `/var/log/wisecow-app-health.log`.
- Usage:
  ```bash
  ./app_health_check.sh https://wisecow.local
  ```

---

## 🔐 Zero-Trust Policy with KubeArmor (PS3)

- `k8s/kubearmor-wisecow-policy.yaml` applies a zero-trust policy:
  - Only allows execution of `bash`, `fortune`, `cowsay`, and `wisecow.sh`.
  - Only allows TCP traffic on port 4499.
- To apply:
  ```bash
  kubectl apply -f k8s/kubearmor-wisecow-policy.yaml
  ```
- Violations can be observed in KubeArmor logs:
  ```bash
  kubectl -n kube-system logs -l app=kubearmor -c kubearmor
  ```

---

## ✅ End Goal

- Wisecow app **containerized**, **deployed to Kubernetes**, **secured with TLS**.
- Automated **CI/CD** pipeline with GitHub Actions.
- System and application health monitoring.
- **Optional:** Zero-trust KubeArmor enforcement.

---

## 📜 License
This project is for educational and assessment purposes.
