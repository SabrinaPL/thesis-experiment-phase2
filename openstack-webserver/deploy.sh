#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# deploy.sh – End-to-end provisioning and configuration
# Usage: ./deploy.sh
# ---------------------------------------------------------------------------
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# ── Step 1: Terraform ──────────────────────────────────────────────────────
echo "==> Initialising Terraform..."
cd "$SCRIPT_DIR/terraform"
terraform init

echo "==> Applying Terraform configuration..."
terraform apply -auto-approve

# Capture outputs
FLOATING_IP=$(terraform output -raw floating_ip)
SSH_USER=$(terraform output -raw ssh_command | grep -oP '(?<=\s)\S+(?=@)')
PRIVATE_KEY=$(terraform output -raw ssh_command | grep -oP '(?<=-i )\S+')

echo "==> Instance ready at $FLOATING_IP"

# ── Step 2: Generate Ansible inventory ─────────────────────────────────────
cd "$SCRIPT_DIR/ansible"
cat > inventory.ini <<EOF
[webservers]
web-server ansible_host=${FLOATING_IP} ansible_user=${SSH_USER} ansible_ssh_private_key_file=${PRIVATE_KEY}

[webservers:vars]
ansible_python_interpreter=/usr/bin/python3
EOF
echo "==> Ansible inventory written to ansible/inventory.ini"

# ── Step 3: Wait for SSH ───────────────────────────────────────────────────
echo "==> Waiting for SSH to become available..."
for i in $(seq 1 30); do
    if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
        -i "$PRIVATE_KEY" "${SSH_USER}@${FLOATING_IP}" exit 2>/dev/null; then
        echo "    SSH is up."
        break
    fi
    echo "    Attempt $i/30 – retrying in 10s..."
    sleep 10
done

# ── Step 4: Ansible ────────────────────────────────────────────────────────
echo "==> Running Ansible playbook..."
ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook \
    -i inventory.ini \
    playbook.yml

echo ""
echo "====================================="
echo "  Deployment complete!"
echo "  Open: http://${FLOATING_IP}"
echo "====================================="
