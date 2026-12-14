#!/usr/bin/env bash
set -euo pipefail

# Script per automatitzar la configuracio SSH local despres de terraform apply.
# 1. Mou les claus .pem generades a ~/.ssh/ amb permis 400.
# 2. Afegeix la configuracio del ProxyJump a ~/.ssh/config (sense duplicar).

SSH_DIR="$HOME/.ssh"
CONFIG_FILE="ssh_config_per_connect.txt"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# 1. Claus privades
for key in bastion.pem private-*.pem; do
  if [ -f "$key" ]; then
    mv -f "$key" "$SSH_DIR/"
    chmod 400 "$SSH_DIR/$(basename "$key")"
  fi
done

# 2. Configuracio del ProxyJump
if [ -f "$CONFIG_FILE" ]; then
  if ! grep -q "Host bastion" "$SSH_DIR/config" 2>/dev/null; then
    cat "$CONFIG_FILE" >> "$SSH_DIR/config"
    chmod 600 "$SSH_DIR/config"
    echo "Configuracio SSH afegida a $SSH_DIR/config"
  else
    echo "La configuracio SSH ja existeix, no s'ha duplicat."
  fi
fi

echo "Fet. Pots connectar amb: ssh bastion, ssh private-1, ssh private-2, ..."
