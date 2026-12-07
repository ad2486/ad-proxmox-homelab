# 02. Template Rocky 9 e nós

Tudo isso é automatizado por `scripts/proxmox/create-template.sh` e `scripts/proxmox/clone-nodes.sh`. Abaixo, o que cada passo faz.

## Chave SSH

No Mac, gerar (se não existir) e copiar a chave **pública**:

```
ssh-keygen -t ed25519
cat ~/.ssh/id_ed25519.pub
```

No node Proxmox, salvar essa linha em `/root/key.pub` (`nano /root/key.pub`). A chave pública contém um comentário no final (normalmente um e-mail), que pode ser trocado antes de salvar.

## Template (VM 9000)

A imagem cloud do Rocky 9 (`Rocky-9-GenericCloud-Base.latest.x86_64.qcow2`) não tem senha nem instalador: toda a configuração vem do cloud-init.

| Comando | O que faz |
|---------|-----------|
| `qm create 9000 --memory 4096 --cores 2 --cpu host --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci --ostype l26 --agent enabled=1` | cria a VM vazia; `--cpu host` repassa o modelo real da CPU; `--agent enabled=1` habilita o guest agent |
| `qm importdisk 9000 <imagem> local-lvm` | importa a imagem como disco (fica `unused0`) |
| `qm set 9000 --scsi0 local-lvm:vm-9000-disk-0 --boot order=scsi0` | usa o disco importado como principal e dá boot por ele |
| `qm set 9000 --ide2 local-lvm:cloudinit` | cria o disco virtual onde o Proxmox grava usuário, chave e IP |
| `qm set 9000 --serial0 socket --vga serial0` | troca a tela por porta serial; sem isso o console fica em branco |
| `qm resize 9000 scsi0 20G` | aumenta o disco de ~10GB pra 20GB (o cloud-init expande o filesystem) |
| `qm set 9000 --ciuser arthur --sshkeys /root/key.pub --ipconfig0 ip=dhcp` | cria o usuário com a chave; sem senha |
| `qm template 9000` | converte em template (somente leitura) |

> O template é a base dos nós. **Nunca apagar**: os nós são linked clones.

## Nós

Para cada nó, `qm clone 9000 10N --name noN`, depois `qm set` com IP fixo e DNS, `--onboot 1` e `qm start`. IDs e IPs:

| Nó | ID | IP |
|----|----|----|
| no1 | 101 | 192.168.15.11 |
| no2 | 102 | 192.168.15.12 |
| no3 | 103 | 192.168.15.13 |

Depois de uns 60 segundos: `ssh arthur@192.168.15.11` (o usuário tem sudo sem senha).

## Snapshots

Depois da configuração base: `qm snapshot 101 base` (idem 102 e 103). Voltar com `qm rollback 101 base`.
