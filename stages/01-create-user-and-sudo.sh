#!/usr/bin/env bash
set -euo pipefail

echo "🪄 Stage 01: Create user 'mark', sudo access & harden SSH — weaving the first threads..."

apt-get update -qq

if ! id -u mark &>/dev/null; then
    echo "🧙‍♂️ Creating user 'mark'..."
    useradd -m -s /usr/bin/bash mark
    echo "mark ALL=(ALL:ALL) ALL" > /etc/sudoers.d/mark
    chmod 440 /etc/sudoers.d/mark
else
    echo "🐌 User 'mark' already exists — skipping safely."
fi

# Set user password interactively (only if not already set)
if [ ! -f /home/mark/.user_password_set ]; then
    echo "🔐 Setting new user password (interactive)..."
    passwd mark
    touch /home/mark/.user_password_set
fi


# Set root password interactively (only if not already set)
if [ ! -f /root/.root_password_set ]; then
    echo "🔐 Setting new root password (interactive)..."
    passwd root
    touch /root/.root_password_set
fi

# Install SSH key for mark (idempotent)
# 🗝️ Placeholder: the real key was removed when this repo was archived.
#    Provide your own public key, e.g.  SSH_PUBKEY="ssh-ed25519 AAAA... you@host" bash install.sh
SSH_PUBKEY="${SSH_PUBKEY:?set SSH_PUBKEY to your SSH public key (paste your public key here)}"
mkdir -p /home/mark/.ssh
printf '%s\n' "$SSH_PUBKEY" > /home/mark/.ssh/authorized_keys
chmod 700 /home/mark/.ssh
chmod 600 /home/mark/.ssh/authorized_keys
chown -R mark:mark /home/mark/.ssh

# Harden SSH
if ! grep -q "^PermitRootLogin no" /etc/ssh/sshd_config; then
    sed -i 's/#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
    sed -i 's/#PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
    echo "PubkeyAuthentication yes" >> /etc/ssh/sshd_config
fi

systemctl restart ssh || true
echo "✨ Stage 01 complete! 'mark' is born and the gates are fortified."
