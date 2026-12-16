# Ubuntu images: mkosi builds each release's rootfs with apt.

variable "GITHUB_SHA" { default = "" }
variable "REGISTRIES" { default = ["ghcr.io/muqtxdir/container-images", "quay.io/muqtxdir/container-images"] }

function "oci_labels" {
  params = [item]
  result = {
    for key, value in {
      "org.opencontainers.image.title"         = "Ubuntu"
      "org.opencontainers.image.description"   = item.description
      "org.opencontainers.image.version"       = item.version
      "org.opencontainers.image.url"           = "https://muqtxdir.com/containers/ubuntu/"
      "org.opencontainers.image.documentation" = "https://github.com/Muqtxdir/container-images/tree/main/os/apt/ubuntu"
      "org.opencontainers.image.source"        = "https://github.com/Muqtxdir/container-images"
      "org.opencontainers.image.revision"      = GITHUB_SHA
      "org.opencontainers.image.vendor"        = "Muqtxdir"
      "org.opencontainers.image.authors"       = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

# <registry>/ubuntu:<tag>-<arch>, joined under <tag> once every arch is built
function "image_tags" {
  params = [tags]
  result = flatten([
    for registry in REGISTRIES : [
      for tag in tags : "${registry}/ubuntu:${tag}-${split("/", BAKE_LOCAL_PLATFORM)[1]}"
    ]
  ])
}

target "default" {
  name   = "ubuntu-${item.release}"
  matrix = {
    item = [
      {
        release = "lts", version = "26.04", tags = ["lts", "latest", "resolute", "26.04"],
        description = "Ubuntu 26.04 LTS, with long-term support."
      },
      {
        release = "rolling", version = "26.10", tags = ["rolling", "stonking", "26.10"],
        description = "Ubuntu 26.10, the newest interim release."
      },
    ]
  }

  pull = true
  # Scheduled builds must pick up package updates, not a cached rootfs.
  no-cache-filter = ["rootfs"]
  # mkosi needs privileges to build the rootfs.
  entitlements = ["security.insecure"]
  contexts = {
    # mkosi and the distro keyrings, for amd64 and arm64
    mkosi-image = "docker-image://ghcr.io/muqtxdir/gh-ci/mkosi-ci:latest"
    release     = item.release
  }

  attest      = ["type=provenance,mode=max", "type=sbom"]
  output      = ["type=image,compression=zstd,oci-mediatypes=true,force-compression=true"]
  tags        = image_tags(item.tags)
  labels      = oci_labels(item)
  annotations = [for key, value in oci_labels(item) : "index,manifest:${key}=${value}"]
}
