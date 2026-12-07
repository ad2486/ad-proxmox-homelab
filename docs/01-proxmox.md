# 01. Proxmox VE

## ISO

Baixar o **Proxmox VE** em proxmox.com/downloads (os outros produtos, Backup Server, Mail Gateway e Datacenter Manager, não servem pra rodar VMs). Gravar no pendrive com balenaEtcher ou `dd` e dar boot em "Install Proxmox VE (Graphical)".

## Instalação

- Disco: padrão (ext4 + LVM-thin). Não usar ZFS, que pede mais RAM e não faz sentido com um disco só.
- Rede de gerenciamento: IP estático fora da faixa do DHCP do roteador.
  - Hostname válido (ex.: `pve.lab.local`), não o `pve.example.invalid` sugerido.
  - Gateway: IP do roteador.
  - DNS: IP do roteador ou `1.1.1.1`. **Se o DNS apontar pra um IP que não existe, o `apt update` falha com "Temporary failure resolving".**
- Na BIOS: virtualização (VT-x/VT-d) ligada, *AC Power Recovery* em *Power On* e *Halt On Errors* em *No Errors*, pro PC subir sozinho e sem monitor.

## Pós-instalação

1. Acessar `https://IP:8006` (ignorar o aviso de certificado). Login `root`.
2. O popup "No valid subscription" é normal e pode ser ignorado.
3. Trocar o repositório: *Node → Updates → Repositories*, desativar os `enterprise` e adicionar **No-Subscription**.
4. *Updates → Refresh → Upgrade*. Reiniciar se o kernel for atualizado.
5. Se o Refresh falhar com erro de resolução de nomes, corrigir o DNS em *Node → System → DNS*.

## Observações

- O shell web do painel intercepta algumas teclas (o Esc do vim, por exemplo). Preferir SSH pelo terminal: `ssh root@IP`.
- Acompanhar o espaço do thin pool com `lvs` (coluna `Data%` da linha `data`). Manter abaixo de ~80%.
