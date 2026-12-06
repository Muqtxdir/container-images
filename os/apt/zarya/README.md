# zarya

Debian, from zarya's own archive in an OCI registry.

zarya's root filesystem, built with [mkosi](https://github.com/systemd/mkosi) from
[zarya](https://github.com/Muqtxdir/zarya)'s copy of Debian at
`ghcr.io/muqtxdir/zarya-oci` and `quay.io/muqtxdir/zarya-oci`, read by apt through
[apt-transport-oci](https://github.com/Muqtxdir/apt-transport-oci). apt spreads its downloads
evenly over both registries, and falls back to the other when one fails. It installs only the
required packages, `apt` and `ca-certificates`, without recommended packages, documentation,
man pages or translations, so you add exactly what your image needs.

## Usage

### From GitHub Container Registry

```sh
docker image pull ghcr.io/muqtxdir/container-images/zarya:lts
podman image pull ghcr.io/muqtxdir/container-images/zarya:lts
```

### From Quay

```sh
docker image pull quay.io/muqtxdir/container-images/zarya:lts
podman image pull quay.io/muqtxdir/container-images/zarya:lts
```

### Build on it

Either registry works in `FROM`:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/zarya:lts
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
USER nonroot
```

## Details

- **Releases:** `lts` follows Debian stable, `latest` follows Debian testing.
- **Platforms:** `linux/amd64` and `linux/arm64`, each built natively.
- **GitHub Container Registry:** `ghcr.io/muqtxdir/container-images/zarya`, every tag on its
  [package page](https://github.com/Muqtxdir/container-images/pkgs/container/zarya).
- **Quay:** `quay.io/muqtxdir/container-images/zarya`, every tag on its
  [repository page](https://quay.io/repository/muqtxdir/container-images/zarya?tab=tags).
- **Tags:** the same on both registries. Each architecture is also tagged on its own, as
  `<tag>-amd64` and `<tag>-arm64`.
- **User:** runs as `root`; an unprivileged `nonroot` user (UID and GID 65532, home
  `/home/nonroot`) is ready for `USER nonroot`.
- **Command:** `/bin/bash`
- **Repositories:** the release, its `-updates` and `-security`, and zarya's own packages,
  each with `main`, `contrib`, `non-free` and `non-free-firmware`, all signed with zarya's key
  (`/usr/share/keyrings/zarya.pgp`).
- **Packages:** `apt` keeps skipping recommended packages, and `dpkg` keeps leaving out
  documentation, man pages and translations, in your own layers too.
- **Rebuilt:** every Monday at 03:00 UTC, to pick up package updates.
- **Attestations:** an SBOM and SLSA provenance are attached to every image.
