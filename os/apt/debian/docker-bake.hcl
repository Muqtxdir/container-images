# Debian images: mkosi builds each release's rootfs with apt.

variable "GITHUB_SHA" { default = "" }
variable "REGISTRIES" { default = ["ghcr.io/muqtxdir/container-images", "quay.io/muqtxdir/container-images"] }

function "oci_labels" {
  params = [item]
  result = {
    for key, value in {
      "org.opencontainers.image.title"         = "Debian"
      "org.opencontainers.image.description"   = item.description
      "org.opencontainers.image.version"       = item.version
      "org.opencontainers.image.url"           = "https://muqtxdir.com/containers/debian/"
      "org.opencontainers.image.documentation" = "https://github.com/Muqtxdir/container-images/tree/main/os/apt/debian"
      "org.opencontainers.image.source"        = "https://github.com/Muqtxdir/container-images"
      "org.opencontainers.image.revision"      = GITHUB_SHA
      "org.opencontainers.image.vendor"        = "Muqtxdir"
      "org.opencontainers.image.authors"       = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

# <registry>/debian:<tag>-<arch>, joined under <tag> once every arch is built
function "image_tags" {
  params = [tags]
  result = flatten([
    for registry in REGISTRIES : [
      for tag in tags : "${registry}/debian:${tag}-${split("/", BAKE_LOCAL_PLATFORM)[1]}"
    ]
  ])
}

target "default" {
  name   = "debian-${item.release}"
  matrix = {
    item = [
      {
        release = "stable", version = "13", tags = ["stable", "latest", "13"],
        description = "Debian 13, the current stable release."
      },
      {
        release = "testing", version = "", tags = ["testing"],
        description = "The next Debian release, while it’s being prepared."
      },
      {
        release = "unstable", version = "", tags = ["unstable"],
        description = "Debian’s development branch, where new packages land first."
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
