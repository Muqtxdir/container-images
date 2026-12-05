# Ubuntu

A familiar base with long-term support releases.

Ubuntu's root filesystem, built with [mkosi](https://github.com/systemd/mkosi) straight from
the Ubuntu archive. It installs `apt` and a small set of core utilities, without recommended
packages, documentation, man pages or translations, so you add exactly what your image needs.

## Usage

### From GitHub Container Registry

```sh
docker image pull ghcr.io/muqtxdir/container-images/ubuntu:lts
podman image pull ghcr.io/muqtxdir/container-images/ubuntu:lts
```

### From Quay

```sh
docker image pull quay.io/muqtxdir/container-images/ubuntu:lts
podman image pull quay.io/muqtxdir/container-images/ubuntu:lts
```

### Build on it

Either registry works in `FROM`:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/ubuntu:lts
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
USER nonroot
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`, each built natively.
- **GitHub Container Registry:** `ghcr.io/muqtxdir/container-images/ubuntu`, every tag on its
  [package page](https://github.com/Muqtxdir/container-images/pkgs/container/ubuntu).
- **Quay:** `quay.io/muqtxdir/container-images/ubuntu`, every tag on its
  [repository page](https://quay.io/repository/muqtxdir/container-images/ubuntu?tab=tags).
- **Tags:** the same on both registries. Each architecture is also tagged on its own, as
  `<tag>-amd64` and `<tag>-arm64`.
- **User:** runs as `root`; an unprivileged `nonroot` user (UID and GID 65532, home
  `/home/nonroot`) is ready for `USER nonroot`.
- **Command:** `/bin/bash`
- **Repositories:** `main`, `restricted`, `universe` and `multiverse`, with `-updates` and
  `-backports`.
- **Packages:** `apt` keeps skipping recommended packages, and `dpkg` keeps leaving out
  documentation, man pages and translations, in your own layers too.
- **Rebuilt:** every Monday at 03:00 UTC, to pick up package updates.
- **Attestations:** an SBOM and SLSA provenance are attached to every image.
