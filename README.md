# Homelab

Laboratório de estudos de infraestrutura e sistemas distribuídos, rodando num PC de mesa antigo (i5-3450, 16GB RAM, SSD 240GB) com Proxmox VE.

## Arquitetura

| Item | Valor |
|------|-------|
| Host | Proxmox VE (`192.168.15.10`, painel em `https://192.168.15.10:8006`) |
| Template | VM `9000`, Rocky Linux 9 (imagem cloud, cloud-init) |
| Nós | `no1` (`101`, `.11`), `no2` (`102`, `.12`), `no3` (`103`, `.13`), cada um com 2 vCPU e 4GB de RAM |
| Containers | Podman rootless no `no1`: Postgres 19 (`pg`) e Portainer |

Por que Rocky 9 e não 10: o Rocky 10 exige CPU com AVX2 (x86-64-v3), e o i5-3450 (Ivy Bridge) não tem.

## Estrutura do repositório

```
docs/                     runbook passo a passo, na ordem
  01-proxmox.md           instalação e pós-instalação do Proxmox
  02-template-e-nos.md    template Rocky 9 e clonagem dos nós
  03-configuracao-nos.md  configuração base dos nós (manual)
  04-containers.md        Postgres e Portainer com Podman rootless
  99-troubleshooting.md   erros que apareceram e como resolver
scripts/proxmox/          scripts rodados no shell do node Proxmox
ansible/                  automação da configuração dos nós e containers
```

## Como usar

Existem dois caminhos equivalentes para configurar os nós:

1. **Manual**: seguir `docs/` na ordem. Serve pra entender o que cada comando faz.
2. **Automatizado**: rodar os scripts do Proxmox e depois o Ansible (ver `ansible/README.md`).

Ordem geral para recriar o lab do zero:

1. Instalar o Proxmox (`docs/01-proxmox.md`).
2. No node: `scripts/proxmox/create-template.sh` e depois `scripts/proxmox/clone-nodes.sh`.
3. Do Mac: `cd ansible && ansible-playbook base.yml containers.yml`.

## Convenções

- Rede `192.168.15.0/24`, gateway `192.168.15.1`.
- Nunca apagar o template `9000`: os nós são linked clones e dependem dele.
- Segredos (senhas, chaves) não entram no repositório. Veja `ansible/group_vars/all.yml`.
