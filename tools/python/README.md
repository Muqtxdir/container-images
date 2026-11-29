# Python

Everything you need to run a Python app.

[Python](https://www.python.org) 3.15 on a [Wolfi](https://wolfi.dev) base assembled with
[apko](https://github.com/chainguard-dev/apko). Three tags cover running an app and building
one. They're listed with their sizes on the
[package page](https://github.com/Muqtxdir/container-images/pkgs/container/python).

| Tag | Adds | Runs as | Starts |
|---|---|---|---|
| `minimal` | only the interpreter, no package manager or shell | `nonroot` | `python3` |
| `latest` | `pip`, `tini`, `bash` and `apk` | `nonroot` | `python3`, under `tini` |
| `dev` | also the Python headers, `uv`, compilers and `git` | `root` | `bash`, under `tini` |

## Usage

Run a script from the current directory:

```sh
docker run --rm -v "$PWD":/app ghcr.io/muqtxdir/container-images/python:latest python3 main.py
podman run --rm -v "$PWD":/app ghcr.io/muqtxdir/container-images/python:latest python3 main.py
```

Or install dependencies with `dev` and run on `minimal`:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/python:dev AS build
COPY . .
RUN uv pip install --target /app/packages -r requirements.txt

FROM ghcr.io/muqtxdir/container-images/python:minimal
COPY --from=build /app /app
ENV PYTHONPATH=/app/packages
CMD ["main.py"]
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`
- **Working directory:** `/app`
- **User:** `minimal` and `latest` run as `nonroot` (UID and GID 65532, home
  `/home/nonroot`); `dev` runs as `root`.
- **Environment:** `PYTHONUNBUFFERED` is set everywhere; `minimal` also sets
  `PYTHONDONTWRITEBYTECODE`, `latest` and `dev` set `PIP_DISABLE_PIP_VERSION_CHECK`, and `dev`
  sets `UV_PYTHON_DOWNLOADS=never` and `UV_LINK_MODE=copy`.
- **Rebuilt:** every Monday at 04:00 UTC, to pick up package updates.
