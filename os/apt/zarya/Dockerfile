# syntax=docker/dockerfile:1.28

# apt reads zarya's archive through apt-transport-oci.
FROM golang AS method

ENV CGO_ENABLED=0

RUN --mount=type=bind,from=apt-transport-oci,target=/src \
    --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    ["go", "-C", "/src", "build", "-trimpath", "-ldflags=-s -w", "-o", "/oci", "./cmd/usr-lib-apt-methods-oci"]

FROM mkosi-image AS rootfs

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

# mkosi's apt needs the oci method and zarya's key, and copies both into the image.
COPY --link --from=method /oci /usr/lib/apt/methods/oci
COPY --link --from=distro zarya.pgp /usr/share/keyrings/zarya.pgp

RUN --security=insecure \
    --mount=type=bind,from=distro,target=/src/apt/distro \
    --mount=type=bind,source=mkosi.conf,target=/src/apt/mkosi.conf \
    --mount=type=bind,source=mkosi.extra,target=/src/apt/mkosi.extra \
    --mount=type=bind,from=release,target=/src/release \
    ["mkosi", "-C", "/src/apt/distro", "--include=/src/release", "build"]

FROM scratch AS image

COPY --link --from=rootfs /out/rootfs/ /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

STOPSIGNAL SIGTERM

CMD ["/bin/bash"]
