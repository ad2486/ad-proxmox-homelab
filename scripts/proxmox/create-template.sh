#!/usr/bin/env bash
# Cria o template Rocky 9 (cloud-init) no Proxmox. Rodar como root no node.
# Uso: SSH_KEY_FILE=/root/key.pub ./create-template.sh
set -euo pipefail

TEMPLATE_ID="${TEMPLATE_ID:-9000}"
STORAGE="${STORAGE:-local-lvm}"
BRIDGE="${BRIDGE:-vmbr0}"
DISK_SIZE="${DISK_SIZE:-20G}"
MEMORY="${MEMORY:-4096}"
CORES="${CORES:-2}"
CI_USER="${CI_USER:-arthur}"
SSH_KEY_FILE="${SSH_KEY_FILE:-/root/key.pub}"
# Rocky 9 (o Rocky 10 exige AVX2, que o i5-3450 nao tem)
IMAGE_URL="${IMAGE_URL:-https://dl.rockylinux.org/pub/rocky/9/images/x86_64/Rocky-9-GenericCloud-Base.latest.x86_64.qcow2}"
IMAGE="/tmp/rocky9-cloud.qcow2"

if [[ ! -s "$SSH_KEY_FILE" ]]; then
  echo "Chave publica nao encontrada em $SSH_KEY_FILE" >&2
  exit 1
fi
if qm status "$TEMPLATE_ID" >/dev/null 2>&1; then
  echo "A VM $TEMPLATE_ID ja existe. Apague-a antes (qm destroy $TEMPLATE_ID) ou mude TEMPLATE_ID." >&2
  exit 1
fi

echo "==> Baixando a imagem"
wget -O "$IMAGE" "$IMAGE_URL"

echo "==> Criando a VM $TEMPLATE_ID"
qm create "$TEMPLATE_ID" --name rocky9-template --memory "$MEMORY" --cores "$CORES" --cpu host \
  --net0 "virtio,bridge=$BRIDGE" --scsihw virtio-scsi-pci --ostype l26 --agent enabled=1

echo "==> Importando o disco"
qm importdisk "$TEMPLATE_ID" "$IMAGE" "$STORAGE"
qm set "$TEMPLATE_ID" --scsi0 "$STORAGE:vm-$TEMPLATE_ID-disk-0" --boot order=scsi0
qm set "$TEMPLATE_ID" --ide2 "$STORAGE:cloudinit"
qm set "$TEMPLATE_ID" --serial0 socket --vga serial0
qm resize "$TEMPLATE_ID" scsi0 "$DISK_SIZE"

echo "==> Configurando o cloud-init"
qm set "$TEMPLATE_ID" --ciuser "$CI_USER" --sshkeys "$SSH_KEY_FILE" --ipconfig0 ip=dhcp

echo "==> Convertendo em template"
qm template "$TEMPLATE_ID"

rm -f "$IMAGE"
echo "Pronto. Proximo passo: ./clone-nodes.sh"
