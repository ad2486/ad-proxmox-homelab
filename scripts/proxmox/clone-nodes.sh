#!/usr/bin/env bash
# Clona o template em N nos com IP fixo. Rodar como root no node Proxmox.
# Uso: ./clone-nodes.sh            (cria no1..no3, IDs 101..103, IPs .11..13)
#      SNAPSHOT=1 ./clone-nodes.sh (tambem tira o snapshot "base" de cada no)
set -euo pipefail

TEMPLATE_ID="${TEMPLATE_ID:-9000}"
NODES="${NODES:-3}"
FIRST_ID="${FIRST_ID:-101}"
NET_PREFIX="${NET_PREFIX:-192.168.15}"
FIRST_HOST="${FIRST_HOST:-11}"
PREFIX_LEN="${PREFIX_LEN:-24}"
GATEWAY="${GATEWAY:-192.168.15.1}"
DNS="${DNS:-1.1.1.1}"
SNAPSHOT="${SNAPSHOT:-0}"

for ((n = 0; n < NODES; n++)); do
  id=$((FIRST_ID + n))
  host=$((FIRST_HOST + n))
  name="no$((n + 1))"
  if qm status "$id" >/dev/null 2>&1; then
    echo "VM $id ($name) ja existe, pulando."
    continue
  fi
  echo "==> $name (id $id, ip $NET_PREFIX.$host)"
  qm clone "$TEMPLATE_ID" "$id" --name "$name"
  qm set "$id" --ipconfig0 "ip=$NET_PREFIX.$host/$PREFIX_LEN,gw=$GATEWAY" --nameserver "$DNS" --onboot 1
  qm start "$id"
done

if [[ "$SNAPSHOT" == "1" ]]; then
  echo "Aguardando os nos subirem..."
  sleep 90
  for ((n = 0; n < NODES; n++)); do
    qm snapshot "$((FIRST_ID + n))" base
  done
fi

echo "Pronto. Teste: ssh arthur@$NET_PREFIX.$FIRST_HOST"
