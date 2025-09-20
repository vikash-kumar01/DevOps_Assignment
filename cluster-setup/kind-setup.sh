#!/bin/bash
# Exit immediately if a command fails
set -e

# ------------------------------
# CONFIGURATION VARIABLES
# ------------------------------
CLUSTER_NAME="dev-cluster"      # Name of the Kubernetes cluster
K8S_VERSION="v1.29.0"           # Kubernetes version to use

# ------------------------------
# STEP 1: CHECK DEPENDENCIES
# ------------------------------

# Check if Docker is installed
if [ ! -x "$(which docker 2>/dev/null)" ]; then
  echo "[ERROR] Docker is not installed or not in PATH."
  echo "Found at: $(command -v docker || echo 'not found')"
  exit 1
fi


# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
  echo "[INFO] Installing kubectl..."
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  chmod +x kubectl
  sudo mv kubectl /usr/local/bin/
fi

# Check if kind is installed
if ! command -v kind &> /dev/null; then
  echo "[INFO] Installing kind..."
  curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.22.0/kind-linux-amd64
  chmod +x ./kind
  sudo mv ./kind /usr/local/bin/kind
fi

# ------------------------------
# STEP 2: CREATE KIND CLUSTER
# ------------------------------
echo "[INFO] Creating Kubernetes cluster with nodes..."
kind create cluster --name $CLUSTER_NAME \
  --image kindest/node:$K8S_VERSION \
  --config kind-config.yaml

# ------------------------------
# STEP 3: SET KUBECTL CONTEXT
# ------------------------------
echo "[INFO] Setting kubectl context..."
kubectl cluster-info --context kind-$CLUSTER_NAME

# ------------------------------
# STEP 4: INSTALL CNI (CALICO)
# ------------------------------
echo "[INFO] Installing Calico CNI for networking..."
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/calico.yaml

# ------------------------------
# STEP 5: VERIFY CLUSTER STATUS
# ------------------------------
echo "[INFO] Waiting for all nodes to be Ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=180s

echo "[INFO] Kubernetes cluster '$CLUSTER_NAME' is ready!"
kubectl get nodes -o wide
