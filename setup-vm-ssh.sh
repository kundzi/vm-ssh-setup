#!/bin/bash
#
# Setup SSH access to a VirtualBox VM from macOS host
#
# Prerequisites:
#   - VirtualBox installed
#   - VM running with NAT networking
#   - SSH server installed in the VM (sudo apt install openssh-server)
#   - SSH server running in the VM (sudo systemctl start ssh)
#
# Usage: ./setup-vm-ssh.sh <vm-name> <vm-username> [host-port]

set -e

VM_NAME="${1:-}"
VM_USER="${2:-}"
HOST_PORT="${3:-2222}"
GUEST_PORT="22"

if [[ -z "$VM_NAME" || -z "$VM_USER" ]]; then
    echo "Usage: $0 <vm-name> <vm-username> [host-port]"
    echo ""
    echo "Arguments:"
    echo "  vm-name      Name of the VirtualBox VM"
    echo "  vm-username  Username on the VM"
    echo "  host-port    Local port to forward (default: 2222)"
    echo ""
    echo "Examples:"
    echo "  $0 kali2 dima"
    echo "  $0 kali2 dima 2223"
    exit 1
fi

echo "==> Checking if VM '$VM_NAME' is running..."
if ! VBoxManage list runningvms | grep -q "\"$VM_NAME\""; then
    echo "Error: VM '$VM_NAME' is not running"
    echo ""
    echo "Available running VMs:"
    VBoxManage list runningvms
    exit 1
fi

echo "==> Checking existing port forwarding rules..."
EXISTING_RULE=$(VBoxManage showvminfo "$VM_NAME" | grep -E "NIC.*Rule.*host port = $HOST_PORT" || true)
if [[ -n "$EXISTING_RULE" ]]; then
    echo "Port $HOST_PORT is already forwarded:"
    echo "$EXISTING_RULE"
else
    echo "==> Adding port forwarding rule (localhost:$HOST_PORT -> VM:$GUEST_PORT)..."
    VBoxManage controlvm "$VM_NAME" natpf1 "ssh,tcp,,$HOST_PORT,,$GUEST_PORT"
    echo "Port forwarding added."
fi

echo ""
echo "==> Checking for SSH key..."
if [[ ! -f ~/.ssh/id_ed25519.pub && ! -f ~/.ssh/id_rsa.pub ]]; then
    echo "No SSH key found. Generating one..."
    ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
fi

echo ""
echo "==> Testing SSH connection..."
if ssh -o ConnectTimeout=5 -o BatchMode=yes -p "$HOST_PORT" "$VM_USER@localhost" "echo 'Key auth works'" 2>/dev/null; then
    echo ""
    echo "==> SSH key authentication already configured!"
else
    echo ""
    echo "==> SSH key not yet authorized on VM."
    echo "    Copying SSH key to VM (you'll need to enter your password once)..."
    echo ""
    ssh-copy-id -p "$HOST_PORT" "$VM_USER@localhost"
fi

echo ""
echo "========================================="
echo "Setup complete!"
echo ""
echo "Connect with:"
echo "  ssh -p $HOST_PORT $VM_USER@localhost"
echo ""
echo "Or add this to ~/.ssh/config:"
echo ""
echo "  Host $VM_NAME"
echo "      HostName localhost"
echo "      Port $HOST_PORT"
echo "      User $VM_USER"
echo ""
echo "Then connect with: ssh $VM_NAME"
echo "========================================="
