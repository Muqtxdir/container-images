# Wolfi

A lean base built with security in mind.

[Wolfi](https://wolfi.dev), the community Linux "undistro" designed for containers,
assembled with [apko](https://github.com/chainguard-dev/apko): BusyBox, `apk` and CA
certificates on top of Wolfi's base layout, and nothing else. Wolfi is a rolling release,
so there's a single tag, `latest`.

## Usage

### From GitHub Container Registry

```sh
docker image pull ghcr.io/muqtxdir/container-images/wolfi:latest
podman image pull ghcr.io/muqtxdir/container-images/wolfi:latest
```

### From Quay

```sh
docker image pull quay.io/muqtxdir/container-images/wolfi:latest
podman image pull quay.io/muqtxdir/container-images/wolfi:latest
```

### Build on it

Either registry works in `FROM`:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/wolfi:latest
RUN apk add --no-cache curl
USER nonroot
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`
- **GitHub Container Registry:** `ghcr.io/muqtxdir/container-images/wolfi`, every tag on its
  [package page](https://github.com/Muqtxdir/container-images/pkgs/container/wolfi).
- **Quay:** `quay.io/muqtxdir/container-images/wolfi`, every tag on its
  [repository page](https://quay.io/repository/muqtxdir/container-images/wolfi?tab=tags).
- **User:** runs as `root`; an unprivileged `nonroot` user (UID and GID 65532, home
  `/home/nonroot`) is ready for `USER nonroot`.
- **Command:** a login shell (`/bin/sh -l`); any command you pass runs through it.
- **Packages:** from Wolfi's own repository, `packages.wolfi.dev`.
- **Rebuilt:** every Monday at 03:30 UTC, to pick up package updates.
