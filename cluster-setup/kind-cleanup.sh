root@Vishal:/home/vikash/k8s-ha-sample# cat kind-cleanup.sh
#!/bin/bash
# Exit immediately if a command fails
set -e

# ------------------------------
# CONFIGURATION VARIABLES
# ------------------------------
CLUSTER_NAME="dev-cluster"   # Must match the name in kind-setup.sh
CONFIG_FILE="kind-config.yaml"

# ------------------------------
# STEP 1: DELETE KIND CLUSTER
# ------------------------------
echo "[INFO] Deleting Kubernetes cluster '$CLUSTER_NAME'..."
kind delete cluster --name $CLUSTER_NAME || {
  echo "[WARN] Cluster '$CLUSTER_NAME' not found or already deleted."
}

# ------------------------------
# STEP 2: REMOVE KIND CONFIG FILE
# ------------------------------
if [ -f "$CONFIG_FILE" ]; then
  echo "[INFO] Removing local kind config file ($CONFIG_FILE)..."
  rm -f $CONFIG_FILE
else
  echo "[INFO] No config file found. Skipping."
fi

# ------------------------------
# STEP 3: CLEANUP DOCKER RESOURCES (optional)
# ------------------------------
echo "[INFO] Cleaning up unused Docker resources (optional step)..."
docker system prune -f --volumes

echo "[INFO] Cleanup complete!"
