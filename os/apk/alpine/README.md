# Alpine

A tiny base for the smallest possible images.

Alpine Linux, assembled with [apko](https://github.com/chainguard-dev/apko) from Alpine's
latest stable repositories: musl, BusyBox, `apk` and CA certificates, and nothing else.
Every tag is listed on the
[package page](https://github.com/Muqtxdir/container-images/pkgs/container/alpine).

## Usage

Pull it:

```sh
docker image pull ghcr.io/muqtxdir/container-images/alpine:latest
podman image pull ghcr.io/muqtxdir/container-images/alpine:latest
```

Or build on it:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/alpine:latest
RUN apk add --no-cache curl
USER nonroot
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`
- **User:** runs as `root`; an unprivileged `nonroot` user (UID and GID 65532, home
  `/home/nonroot`) is ready for `USER nonroot`.
- **Command:** a login shell (`/bin/sh -l`); any command you pass runs through it.
- **Repositories:** `main` and `community` of Alpine's latest stable release.
- **Rebuilt:** every Monday at 03:30 UTC, to pick up package updates.
