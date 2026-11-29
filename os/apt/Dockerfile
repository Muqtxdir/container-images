# syntax=docker/dockerfile:1.28

FROM mkosi-image AS rootfs

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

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
