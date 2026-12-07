# Ansible

Configura os nós Rocky 9 a partir do Mac.

## Requisitos

```
brew install ansible
ansible-galaxy collection install -r requirements.yml
```

Os nós precisam estar no ar com a sua chave SSH (feito pelo cloud-init do template).

## Uso

```
ansible all -m ping                                   # testa a conexão
ansible-playbook base.yml                             # base dos nós
ansible-playbook containers.yml -e pg_password=...    # Postgres + Portainer no no1
```

O usuário `arthur` tem `sudo` sem senha (cloud-init), então não precisa de `--ask-become-pass`.

## O que cada playbook faz

- `base.yml` (todos os nós): atualiza pacotes, instala ferramentas de rede/teste, preenche `/etc/hosts`, liga o guest agent e o firewalld.
- `containers.yml` (grupo `containers`, hoje só o `no1`): habilita linger e o socket do Podman, instala os Quadlets do Postgres e do Portainer e sobe os serviços. Eles voltam sozinhos depois de um reboot.

## Observações

- Rodar duas vezes não deve alterar nada (idempotente).
- A senha do Postgres **não** fica no repositório: passar com `-e pg_password=...` ou usar `ansible-vault`.
- Containers criados na mão com os mesmos nomes precisam ser removidos antes (`podman rm -f pg portainer`); os dados continuam nos volumes `pgdata` e `portainer_data`.
- Estes playbooks foram escritos a partir dos passos feitos à mão, mas ainda não foram executados contra os nós. Rode primeiro com `--check` e revise o resultado.
