# 03. Configuração base dos nós

Automatizada por `ansible/base.yml`. Manualmente, em cada nó:

## Atualizar

```
sudo dnf update -y
```

## Nomes dos nós

O `/etc/hosts` é gerenciado pelo cloud-init (`manage_etc_hosts`): ele regenera o arquivo **a cada boot** a partir de `/etc/cloud/templates/hosts.redhat.tmpl`. Escrever só no `/etc/hosts` não persiste. As entradas precisam ir nos dois lugares:

```
sudo tee -a /etc/hosts <<EOF
192.168.15.11 no1
192.168.15.12 no2
192.168.15.13 no3
EOF
```

O `ansible/base.yml` faz isso de forma idempotente (com `blockinfile`), então prefira ele. O método manual acima acrescenta linhas a cada execução

Para conferir, reinincie o nó e rode `cat /etc/hosts`: as três entradas devem continuar lá.

## Guest agent

A imagem já traz o pacote `qemu-guest-agent`. O Proxmox precisa ter o agente habilitado na VM (`qm set <id> --agent enabled=1`) **e a VM precisa ter sido desligada e ligada de novo** depois disso. Só então:

```
sudo systemctl enable --now qemu-guest-agent
```

Se rodar isso antes, o comando trava ~90s esperando o dispositivo `org.qemu.guest_agent.0`. Com o agente funcionando, o Proxmox mostra o IP da VM e congela o filesystem nos snapshots.

## Ferramentas para testes de falha

```
sudo dnf install -y iproute-tc iptables-nft tcpdump nmap-ncat
```

## Firewall

A imagem cloud não vem com firewalld.

```
sudo dnf install -y firewalld
sudo systemctl enable --now firewalld
sudo firewall-cmd --permanent --add-port=PORTA/tcp
sudo firewall-cmd --reload
```

O SSH já vem liberado. **Sempre que um serviço novo rodar no nó e não abrir do Mac, o firewall é o primeiro suspeito.**
