# zarya

Debian with only its required packages, `apt` and `ca-certificates`, installed from [zarya](https://github.com/Muqtxdir/zarya)'s archive.

| Tag | Release | GHCR | Quay |
|---|---|---|---|
| `lts` | Debian stable | `ghcr.io/muqtxdir/container-images/zarya:lts` | `quay.io/muqtxdir/container-images/zarya:lts` |
| `latest` | Debian testing | `ghcr.io/muqtxdir/container-images/zarya:latest` | `quay.io/muqtxdir/container-images/zarya:latest` |

Runs as `root`. A `nonroot` user (UID and GID 65532) is ready for `USER nonroot`.
