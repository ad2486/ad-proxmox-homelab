# Troubleshooting

Erros que apareceram na montagem do lab.

| Sintoma | Causa | Solução |
|---------|-------|---------|
| `apt update`: "Temporary failure resolving" | DNS da instalação aponta pra IP inexistente | *Node → System → DNS*: usar o roteador ou `1.1.1.1` |
| Popup "No valid subscription" | Proxmox sem assinatura | Ignorar; trocar o repo enterprise pelo No-Subscription |
| vim trava o shell web (Esc tira o foco) | O navegador intercepta teclas | Usar SSH pelo terminal, ou `Ctrl+C` no vim |
| `systemctl enable --now qemu-guest-agent` trava | Agente não habilitado na VM (ou VM não reiniciada) | `qm set <id> --agent enabled=1`, desligar e ligar a VM, repetir |
| `firewall-cmd: command not found` | Imagem cloud sem firewalld | Instalar e habilitar `firewalld` |
| Serviço roda no nó mas não abre do Mac | firewalld ativo sem a porta liberada | `firewall-cmd --permanent --add-port=...` e `--reload` |
| `systemctl enable`: "Unit file ... does not exist" (unit movida de `~`) | Contexto SELinux errado herdado da home | `restorecon -v /etc/systemd/system/<unit>` e `daemon-reload` |
| Container do Postgres não persiste dados / erro de volume | Volume no caminho antigo (`.../data`) em Postgres 18+ | Montar em `/var/lib/postgresql` |
| `podman ps` remoto vazio | Containers estão no Podman do root | Recriar como usuário (rootless) |
| Portainer: setup token / timeout na criação do admin | Token nos logs; janela de ~5 min | `podman logs portainer`; `podman restart portainer` |
| Rocky 10 não inicia | CPU sem AVX2 (x86-64-v3) | Usar Rocky 9 |
