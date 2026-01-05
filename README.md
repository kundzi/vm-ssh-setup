# VirtualBox VM SSH Setup

Scripts and documentation for setting up SSH access from macOS to VirtualBox VMs.

## The Problem

VirtualBox VMs using NAT networking are not directly accessible from the host. You need to configure port forwarding to SSH into them.

## Quick Setup

```bash
./setup-vm-ssh.sh <vm-name> <username>
```

Example:
```bash
./setup-vm-ssh.sh kali2 dima
```

## Manual Steps (What the Script Does)

### 1. Enable SSH in the VM

Inside the VM, run:
```bash
sudo apt install openssh-server   # if not installed
sudo systemctl enable ssh --now
```

### 2. Add Port Forwarding

From macOS, forward a local port to the VM's SSH port:
```bash
VBoxManage controlvm "VM_NAME" natpf1 "ssh,tcp,,2222,,22"
```

This forwards `localhost:2222` on your Mac to port `22` in the VM.

### 3. Copy SSH Key

Copy your public key to the VM (enter password once):
```bash
ssh-copy-id -p 2222 username@localhost
```

### 4. Connect

```bash
ssh -p 2222 username@localhost
```

## SSH Config (Optional)

Add to `~/.ssh/config` for easier access:

```
Host kali
    HostName localhost
    Port 2222
    User dima
```

Then connect with just:
```bash
ssh kali
```

## VirtualBox Management Commands

### List VMs

```bash
# List all VMs
VBoxManage list vms

# List running VMs
VBoxManage list runningvms
```

### VM Information

```bash
# Full VM info (human readable)
VBoxManage showvminfo "VM_NAME"

# Machine-readable format (good for scripting)
VBoxManage showvminfo "VM_NAME" --machinereadable
```

### Network Configuration

```bash
# Check network adapter settings
VBoxManage showvminfo "VM_NAME" --machinereadable | grep -E 'nic|natpf|hostonlyadapter|bridgeadapter'

# View port forwarding rules
VBoxManage showvminfo "VM_NAME" | grep "NIC.*Rule"
```

### Port Forwarding

```bash
# Add port forwarding rule (while VM is running)
# Format: "name,protocol,,host-port,,guest-port"
VBoxManage controlvm "VM_NAME" natpf1 "ssh,tcp,,2222,,22"

# Add rule for HTTP
VBoxManage controlvm "VM_NAME" natpf1 "http,tcp,,8080,,80"

# Remove a port forwarding rule
VBoxManage controlvm "VM_NAME" natpf1 delete "ssh"
```

### Start/Stop VMs

```bash
# Start VM (headless - no GUI window)
VBoxManage startvm "VM_NAME" --type headless

# Start VM with GUI
VBoxManage startvm "VM_NAME"

# Graceful shutdown (sends ACPI power button signal)
VBoxManage controlvm "VM_NAME" acpipowerbutton

# Force power off (like pulling the plug)
VBoxManage controlvm "VM_NAME" poweroff

# Save state (hibernate)
VBoxManage controlvm "VM_NAME" savestate
```

### Snapshots

```bash
# Take a snapshot
VBoxManage snapshot "VM_NAME" take "snapshot-name"

# List snapshots
VBoxManage snapshot "VM_NAME" list

# Restore a snapshot
VBoxManage snapshot "VM_NAME" restore "snapshot-name"

# Delete a snapshot
VBoxManage snapshot "VM_NAME" delete "snapshot-name"
```

## Monitoring SSH Connections (from inside VM)

Watch connections in real-time:
```bash
journalctl -u ssh -f
```

## Troubleshooting

**"Connection refused"**
- SSH server not running in VM: `sudo systemctl start ssh`

**"Connection closed"**
- SSH server might be misconfigured or still starting up

**"Permission denied (publickey,password)"**
- Key not copied yet, or wrong username
- Run `ssh-copy-id` again

**Port already in use**
- Choose a different host port: `./setup-vm-ssh.sh kali2 dima 2223`

**Can't find VM**
- Check the exact VM name with `VBoxManage list vms`
- Names are case-sensitive
