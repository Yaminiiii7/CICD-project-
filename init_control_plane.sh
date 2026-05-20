#!/usr/bin/env bash
set -euo pipefail

# Optional: set POD_NETWORK_CIDR if you want a specific CIDR for Calico compatibility.
# Example for many CNIs: POD_NETWORK_CIDR="192.168.0.0/16"
# For Flannel use: 10.244.0.0/16
POD_NETWORK_CIDR="${POD_NETWORK_CIDR:-}"  # leave empty to skip --pod-network-cidr

# Calico manifest to apply (you can change version if desired)
CALICO_MANIFEST_URL="https://raw.githubusercontent.com/projectcalico/calico/v3.26.0/manifests/calico.yaml"

echo "[1/6] Pull kubeadm control-plane images"
sudo kubeadm config images pull

echo "[2/6] Initialize control-plane (kubeadm init)"
if [ -f /etc/kubernetes/admin.conf ]; then
  echo "kubeadm appears to have already initialized (/etc/kubernetes/admin.conf exists). Skipping init."
else
  if [ -n "${POD_NETWORK_CIDR}" ]; then
    echo "Running: sudo kubeadm init --pod-network-cidr=${POD_NETWORK_CIDR} --upload-certs"
    sudo kubeadm init --pod-network-cidr="${POD_NETWORK_CIDR}" --upload-certs
  else
    echo "Running: sudo kubeadm init --upload-certs"
    sudo kubeadm init --upload-certs
  fi
fi

# Determine invoking user's home to copy kubeconfig for them
USER_HOME="${HOME}"
if [ -n "${SUDO_USER:-}" ] && [ "${SUDO_USER}" != "root" ]; then
  USER_HOME="$(getent passwd "${SUDO_USER}" | cut -d: -f6)"
  INVOKING_USER="${SUDO_USER}"
else
  INVOKING_USER="$(id -un)"
fi
echo "[3/6] Installing kubeconfig for user ${INVOKING_USER} (home: ${USER_HOME})"

sudo mkdir -p "${USER_HOME}/.kube"
sudo cp -i /etc/kubernetes/admin.conf "${USER_HOME}/.kube/config"
sudo chown "${INVOKING_USER}":"${INVOKING_USER}" "${USER_HOME}/.kube/config"

# Use KUBECONFIG to run kubectl regardless of PATH
export KUBECONFIG="${USER_HOME}/.kube/config"

echo "[4/6] Applying Calico CNI from ${CALICO_MANIFEST_URL}"
kubectl apply -f "${CALICO_MANIFEST_URL}"

echo "[5/6] Waiting for kube-system pods to become Ready (simple loop)"
for i in {1..60}; do
  NOTREADY=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | awk '{print $3}' | egrep -v "Completed|Running" || true)
  if [ -z "${NOTREADY}" ]; then
    echo "All kube-system pods appear Running/Completed."
    break
  fi
  echo "Pods not ready yet (attempt $i/60). Sleeping 5s..."
  sleep 5
done

echo "[6/6] Print kubeadm join command for workers (if possible)"
sudo kubeadm token create --print-join-command || true

echo ""
echo "Control-plane initialization complete. Use kubectl as the invoking user:"
echo "  export KUBECONFIG=${USER_HOME}/.kube/config"
kubectl version --client --output=yaml || true