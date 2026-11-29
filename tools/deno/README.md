# Deno

Everything you need to run a Deno app.

[Deno](https://deno.com), the JavaScript and TypeScript runtime, on a
[Wolfi](https://wolfi.dev) base assembled with [apko](https://github.com/chainguard-dev/apko).
Three tags cover running an app and building one. They're listed with their sizes on the
[package page](https://github.com/Muqtxdir/container-images/pkgs/container/deno).

| Tag | Adds | Runs as | Starts |
|---|---|---|---|
| `minimal` | only the Deno runtime, no shell | `nonroot` | `deno --help` |
| `latest` | `tini`, `bash` and `apk` | `nonroot` | `deno`, under `tini` |
| `dev` | also `git` and `libstdc++` | `root` | `bash`, under `tini` |

## Usage

Run an app from the current directory:

```sh
docker run --rm -v "$PWD":/app ghcr.io/muqtxdir/container-images/deno:latest deno run main.ts
podman run --rm -v "$PWD":/app ghcr.io/muqtxdir/container-images/deno:latest deno run main.ts
```

Or build an image for it:

```dockerfile
FROM ghcr.io/muqtxdir/container-images/deno:latest
COPY . .
RUN deno install --entrypoint main.ts
CMD ["deno", "run", "--allow-net", "main.ts"]
```

## Details

- **Platforms:** `linux/amd64` and `linux/arm64`
- **Working directory:** `/app`
- **User:** `minimal` and `latest` run as `nonroot` (UID and GID 65532, home
  `/home/nonroot`); `dev` runs as `root`.
- **Environment:** `DENO_DIR` is `/home/nonroot/.cache/deno` (`/deno-dir` on `dev`), and
  `DENO_NO_UPDATE_CHECK` and `DENO_NO_PROMPT` are set.
- **Rebuilt:** every Monday at 04:00 UTC, to pick up package updates.
