# 04. Containers com Podman rootless (no1)

Containers rodam como o usuário `arthur`, sem `sudo`. Isso dá um socket por usuário (`/run/user/1000/podman/podman.sock`), usado pelo Portainer e por conexões remotas, e um container comprometido não vira root no host.

Automatizado por `ansible/containers.yml`, que usa **Quadlet** (arquivos `.container` em `~/.config/containers/systemd/`). Abaixo, o caminho manual.

## Preparação

```
sudo loginctl enable-linger arthur     # serviços de usuário rodam sem login
systemctl --user enable --now podman.socket
ls /run/user/1000/podman/podman.sock
```

## Postgres

```
podman run -d --name pg -p 5432:5432 \
  -e POSTGRES_USER=dev -e POSTGRES_PASSWORD=<senha> -e POSTGRES_DB=devdb \
  -v pgdata:/var/lib/postgresql \
  docker.io/library/postgres:19
sudo firewall-cmd --permanent --add-port=5432/tcp && sudo firewall-cmd --reload
```

- A partir do Postgres 18, a imagem oficial espera o volume em `/var/lib/postgresql` (e não mais em `/var/lib/postgresql/data`).
- Teste do Mac: `psql -h 192.168.15.11 -U dev devdb`.

## Portainer

```
podman run -d --name portainer -p 9443:9443 \
  --security-opt label=disable \
  -v /run/user/1000/podman/podman.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  docker.io/portainer/portainer-ce:lts
sudo firewall-cmd --permanent --add-port=9443/tcp && sudo firewall-cmd --reload
```

- Painel em `https://192.168.15.11:9443`. A criação do admin expira alguns minutos depois do container subir; se aparecer timeout, `podman restart portainer`.
- Se a tela pedir um setup token, ele está nos logs: `podman logs portainer`.
- Edge Compute: deixar desligado.
- `label=disable` é por causa do SELinux, que bloqueia o acesso ao socket.

## Subir no boot (sem Quadlet)

```
mkdir -p ~/.config/systemd/user && cd ~/.config/systemd/user
podman generate systemd --new --files --name pg
systemctl --user daemon-reload
systemctl --user enable container-pg
```

(`generate systemd` está depreciado; o Quadlet do Ansible é o caminho recomendado.)

## Diferenças do rootless

- Portas abaixo de 1024 não funcionam por padrão (`sysctl net.ipv4.ip_unprivileged_port_start=80` libera).
- Volumes e imagens são por usuário (`~/.local/share/containers`).
- Containers do root (`sudo podman`) não aparecem para o usuário.

## Conexão remota do Mac

```
brew install podman
podman system connection add no1 --identity ~/.ssh/id_ed25519 \
  ssh://arthur@192.168.15.11/run/user/1000/podman/podman.sock
podman --connection no1 ps
```

O Podman Desktop v1.31 não listou essa conexão em *Settings → Resources*; o CLI funciona, e o Portainer cobre a parte visual.
