# Kubernetes High Availability & Scalability Sample

## Overview

This project demonstrates a robust, production-grade Kubernetes environment with high availability and scalability. It includes:

- Automated cluster setup using Kind
- NGINX Ingress Controller
- Highly available and scalable sample web application
- Zero-downtime rolling updates
- PostgreSQL database
- All manifests, scripts, and documentation

---

## 1. Cluster Setup

### Prerequisites

- Docker installed
- kubectl installed
- kind (Kubernetes IN Docker) installed

### Steps

1. **Provision the Cluster**

   ```sh
   cd cluster-setup
   ./kind-setup.sh
   ```

2. **Verify Cluster**

   ```sh
   kubectl get nodes
   kubectl get pods -A
   ```

---

## 2. Deploy NGINX Ingress Controller

1. **Install NGINX Ingress**

   ```sh
   kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.9.4/deploy/static/provider/kind/deploy.yaml
   ```

2. **Check Ingress Controller**

   ```sh
   kubectl get pods -n ingress-nginx
   kubectl get svc -n ingress-nginx
   ```

---

## 3. Deploy Highly Available & Scalable Application

1. **Deploy Sample App with Helm**

   ```sh
   cd k8s
   helm install ha-sample . -n production --create-namespace
   ```

2. **Verify Deployment**

   ```sh
   kubectl get pods -n production
   kubectl get svc -n production
   ```

3. **Resource Requests & Limits**

   - See `k8s/ha-sample/templates/deployment.yaml` for resource settings.

> **Note:** The Helm chart will automatically deploy all required resources, including:
> - The sample web application
> - Ingress resource for HTTP routing
> - PostgreSQL database (if enabled in `values.yaml`)
> - Service, ConfigMap, and Job for database initialization


## 4. Configure Ingress

The Ingress resource is included and managed by the Helm chart. No manual application is required.

To test access to your app after Helm deployment:
  - Get ingress IP:
    ```sh
    kubectl get ingress -n production
    ```
  - Access app via curl:
    ```sh
    curl http://ha.local
    ```


## 5. Zero-Downtime Updates

- Rolling updates are configured in `deployment.yaml`:

  ```yaml
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  ```

- To update the app:

  ```sh
  kubectl set image deployment/ha-sample-app ha-sample-app=<new-image>
  ```

- kubectl rollout status deployment/ha-sample-app

  ```sh
  kubectl rollout status deployment/ha-sample-app
  ```
- If something goes wrong, rollback is easy:

  ```sh
  kubectl rollout status deployment/ha-sample-app
  ```
---

## 6. Database Deployment (Bonus)

PostgreSQL is deployed via Helm chart in `k8s/ha-sample/charts/postgresql-15.2.5.tgz` if enabled in `values.yaml`.
Configuration in `values.yaml`.
No manual deployment is required; Helm manages the database lifecycle.

### Database Initialization

The Helm chart also includes:

- `initdb-configmap.yaml`: Provides an SQL script to initialize the database schema and seed data.
- `initdb-job.yaml`: Runs a Kubernetes Job to execute the SQL script against the PostgreSQL database on startup.

Both resources are automatically created and managed by Helm during deployment. No manual steps are needed for database initialization.


## 7. Automation

- All cluster and resource provisioning scripts are in `cluster-setup/`.
- Helm charts are in `k8s/ha-sample/`.

---

## 8. Useful kubectl Commands

- **Pods & Nodes Status**
  ```sh
  kubectl get nodes
  kubectl get pods -A
  ```
- **List Services**
  ```sh
  kubectl get svc
  ```
- **Ingress Access**
  ```sh
  kubectl get ingress
  ```

---

## 9. Submission

- Push all code, manifests, and documentation to your GitHub repository.

---

## 10. Screenshots

Include screenshots of:

- **Cluster nodes and pods:**
  ![Cluster nodes](screenshots/nodes.png)
  ![Cluster pods](screenshots/pods.png)

- **Service list:**
  ![Service list](screenshots/service.png)

- **Ingress access (browser/curl output):**
  ![Ingress access](screenshots/acessApp.png)
---

## 11. All Kubernetes Manifests

- All manifests are in `k8s/ha-sample/templates/`.

---

## 12. Cleanup

To delete the cluster:

```sh
cd cluster-setup
./kind-cleanup.sh
```

---

## Directory Structure

```
app/
  app.js
  Dockerfile
  package.json
cluster-setup/
  kind-cleanup.sh
  kind-config.yaml
  kind-setup.sh
k8s/
  ha-sample/
    Chart.lock
    Chart.yaml
    values.yaml
    charts/
      postgresql-15.2.5.tgz
    templates/
      _helpers.tpl
      deployment.yaml
      ingress.yaml
      initdb-configmap.yaml
      initdb-job.yaml
      service.yaml
```