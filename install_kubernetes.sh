#!/usr/bin/env bash
set -euo pipefail
echo "Starting Kubernetes preflight + install..."

K8S_MINOR="v1.29"   # change if you want another v1.xx

# --- Cleanup any bogus manually-downloaded kubectl that may shadow /usr/bin ---
if [ -f /usr/local/bin/kubectl ]; then
  echo "[0] Removing stale /usr/local/bin/kubectl (may be a broken HTML file)"
  sudo rm -f /usr/local/bin/kubectl || true
fi

echo "[1/8] Update and install prerequisites"
sudo apt-get update -y
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release

echo "[2/8] Disable swap (kubelet requirement)"
sudo swapoff -a
# comment out swap entries in fstab (backup created)
sudo sed -i.bak '/\sswap\s/s/^/#/' /etc/fstab || true

echo "[3/8] Kernel modules + sysctl"
sudo modprobe overlay || true
sudo modprobe br_netfilter || true

cat <<'EOF' | sudo tee /etc/modules-load.d/k8s.conf >/dev/null
overlay
br_netfilter
EOF

cat <<'EOF' | sudo tee /etc/sysctl.d/k8s.conf >/dev/null
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sudo sysctl --system

echo "[4/8] Install containerd runtime"
sudo apt-get update -y
sudo apt-get install -y containerd

# ensure config dir exists and configure systemd cgroup driver
sudo mkdir -p /etc/containerd
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
# set systemd cgroup driver if present in config
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml || true
sudo systemctl restart containerd
sudo systemctl enable --now containerd

echo "[5/8] Prepare apt keyrings/dirs"
sudo mkdir -p /etc/apt/keyrings /etc/apt/sources.list.d

echo "[6/8] Install Kubernetes APT repo (v${K8S_MINOR})"
# fetch and dearmor the repo key
curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/Release.key" \
  | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

# write apt source list using tee (avoid sudo+redirect pitfalls)
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/ /" \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null

sudo apt-get update -y

echo "[7/8] Install kubelet kubeadm kubectl (v1.29)"
# Note: adjust exact version numbers if you need a specific patch version
sudo apt-get install -y kubelet="1.29.0-*" kubeadm="1.29.0-*" kubectl="1.29.0-*"
sudo apt-mark hold kubelet kubeadm kubectl

# optional utilities
sudo apt-get install -y jq || true

echo "[8/8] Enable kubelet (it will start once packages installed)"
sudo systemctl enable --now kubelet || true

echo "Done. Versions:"
kubeadm version -o short || true
# ensure we call the system kubectl (which should now be in PATH from apt)
kubectl version --client --output=yaml || true
containerd --version || true