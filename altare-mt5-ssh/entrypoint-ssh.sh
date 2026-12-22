#!/usr/bin/env bash
set -Eeuo pipefail

SSH_PORT="${SSH_PORT:-28006}"
SSH_AUTHORIZED_KEY="${SSH_AUTHORIZED_KEY:-}"

if [[ ! "$SSH_PORT" =~ ^[0-9]{1,5}$ ]] || (( SSH_PORT < 1 || SSH_PORT > 65535 )); then
  echo "[ssh] ERROR: SSH_PORT must be a valid TCP port."
  exit 1
fi
if [[ -z "$SSH_AUTHORIZED_KEY" ]]; then
  echo "[ssh] ERROR: Set SSH_AUTHORIZED_KEY to your PC's public key."
  exit 1
fi
if [[ ! -x /usr/local/bin/mt5-entrypoint-original.sh ]]; then
  echo "[ssh] ERROR: Original MT5 entrypoint is missing."
  exit 1
fi

mkdir -p /run/sshd /etc/ssh/sshd_config.d
ssh-keygen -A
install -d -o trader -g trader -m 0700 /home/trader/.ssh
printf '%s\n' "$SSH_AUTHORIZED_KEY" > /home/trader/.ssh/authorized_keys
chown trader:trader /home/trader/.ssh/authorized_keys
chmod 0600 /home/trader/.ssh/authorized_keys

cat > /etc/ssh/sshd_config.d/99-mt5-control.conf <<EOF
Port ${SSH_PORT}
ListenAddress 0.0.0.0
PubkeyAuthentication yes
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AllowUsers trader
AuthorizedKeysFile .ssh/authorized_keys
UsePAM yes
X11Forwarding no
AllowTcpForwarding yes
PermitTunnel no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 60
ClientAliveCountMax 2
UseDNS no
EOF

/usr/sbin/sshd -t
/usr/sbin/sshd
echo "[ssh] SSH enabled on TCP ${SSH_PORT} for trader (public-key only)."
exec /usr/local/bin/mt5-entrypoint-original.sh "$@"
