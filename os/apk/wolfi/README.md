# Wolfi

A lean base built with security in mind.

[Wolfi](https://wolfi.dev), the community Linux "undistro" designed for containers,
assembled with [apko](https://github.com/chainguard-dev/apko): BusyBox, `apk` and CA
certificates on top of Wolfi's base layout, and nothing else. Wolfi is a rolling release,
so there's a single tag. It's listed on the
[package page](https://github.com/Muqtxdir/container-images/pkgs/container/wolfi).

## Usage

Pull it:

```sh
docker image pull ghcr.io/muqtxdir/container-images/wolfi:latest
podman image pull ghcr.io/muqtxdir/container-images/wolfi:latest
```

Or build on it:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/wolfi:latest
RUN apk add --no-cache curl
USER nonroot
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`
- **User:** runs as `root`; an unprivileged `nonroot` user (UID and GID 65532, home
  `/home/nonroot`) is ready for `USER nonroot`.
- **Command:** a login shell (`/bin/sh -l`); any command you pass runs through it.
- **Packages:** from Wolfi's own repository, `packages.wolfi.dev`.
- **Rebuilt:** every Monday at 03:30 UTC, to pick up package updates.
