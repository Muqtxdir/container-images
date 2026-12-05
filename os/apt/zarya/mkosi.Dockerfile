# syntax=docker/dockerfile:1.28

# mkosi, with what apt needs to read zarya's archive: apt-transport-oci and zarya's key.

FROM golang AS method

ENV CGO_ENABLED=0

RUN --mount=type=bind,from=apt-transport-oci,target=/src \
    --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    ["go", "-C", "/src", "build", "-trimpath", "-ldflags=-s -w", "-o", "/oci", "./cmd/usr-lib-apt-methods-oci"]

FROM mkosi-image

COPY --link --from=method /oci /usr/lib/apt/methods/oci
COPY --link zarya.pgp /usr/share/keyrings/zarya.pgp
