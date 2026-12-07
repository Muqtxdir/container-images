# Python

Python 3.15 on Wolfi.

| Tag | What's in it | Runs as | GHCR | Quay |
|---|---|---|---|---|
| `minimal` | only Python | `nonroot` | `ghcr.io/muqtxdir/container-images/python:minimal` | `quay.io/muqtxdir/container-images/python:minimal` |
| `latest` | also `pip`, `bash` and `apk` | `nonroot` | `ghcr.io/muqtxdir/container-images/python:latest` | `quay.io/muqtxdir/container-images/python:latest` |
| `dev` | also the Python headers, `uv`, compilers and `git` | `root` | `ghcr.io/muqtxdir/container-images/python:dev` | `quay.io/muqtxdir/container-images/python:dev` |

`nonroot` is UID and GID 65532.
