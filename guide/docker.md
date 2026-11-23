# Docker on Linux

## Install on Fedora

Add the Docker repository.

```bash
sudo dnf config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
```

Install Docker Engine and its plugins.

```bash
sudo dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

## Enable Docker and set user access

On a systemd installation, enable and start Docker.

```bash
sudo systemctl enable --now docker.service
```

To use Docker without `sudo`, add your user to the `docker` group. Membership grants root-level access. Sign out and back in afterward.

```bash
sudo usermod -aG docker "$USER"
```
