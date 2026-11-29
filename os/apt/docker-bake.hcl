# APT-based OS images: builds rootfs using mkosi and the APT package manager.

variable "GITHUB_SHA" { default = "" }
variable "REGISTRY" { default = "ghcr.io/muqtxdir/container-images" }
variable "REPOSITORY_URL" { default = "https://github.com/Muqtxdir/container-images" }
variable "SITE_URL" { default = "https://muqtxdir.com/containers" }

target "os" {
  pull       = true
  dockerfile = "Dockerfile"
  # Scheduled builds must pick up package updates, not a cached rootfs.
  no-cache-filter = ["rootfs"]
  attest          = ["type=provenance,mode=max", "type=sbom"]
  output          = ["type=image,compression=zstd,oci-mediatypes=true,force-compression=true"]

  contexts = {
    # system-images' mkosi image: mkosi and the distro keyrings.
    mkosi-image = "docker-image://ghcr.io/slipspace-infra/system-images/mkosi:latest"
  }
}

function "oci_labels" {
  params = [item]
  result = {
    for key, value in {
      "org.opencontainers.image.title"         = TITLES[item.distro]
      "org.opencontainers.image.description"   = item.description
      "org.opencontainers.image.version"       = item.version
      "org.opencontainers.image.url"           = "${SITE_URL}/${item.distro}/"
      "org.opencontainers.image.documentation" = "${REPOSITORY_URL}/tree/main/os/apt/${item.distro}"
      "org.opencontainers.image.source"        = REPOSITORY_URL
      "org.opencontainers.image.revision"      = GITHUB_SHA
      "org.opencontainers.image.vendor"        = "Muqtxdir"
      "org.opencontainers.image.authors"       = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

# The same metadata on the image index and manifest.
function "oci_annotations" {
  params = [item]
  result = [for key, value in oci_labels(item) : "index,manifest:${key}=${value}"]
}

function "image_tags" {
  params = [name, tags]
  result = [for tag in tags : "${REGISTRY}/${name}:${tag}"]
}

variable "TITLES" {
  default = {
    debian = "Debian"
    ubuntu = "Ubuntu"
  }
}

variable "RELEASES" {
  default = [
    {
      distro = "debian", release = "stable", version = "13", tags = ["stable", "latest", "13"],
      description = "Debian 13, the current stable release."
    },
    {
      distro = "debian", release = "testing", version = "", tags = ["testing"],
      description = "The next Debian release, while it’s being prepared."
    },
    {
      distro = "debian", release = "unstable", version = "", tags = ["unstable"],
      description = "Debian’s development branch, where new packages land first."
    },
    {
      distro = "ubuntu", release = "lts", version = "26.04", tags = ["lts", "latest", "resolute", "26.04"],
      description = "Ubuntu 26.04 LTS, with long-term support."
    },
    {
      distro = "ubuntu", release = "rolling", version = "26.10", tags = ["rolling", "stonking", "26.10"],
      description = "Ubuntu 26.10, the newest interim release."
    },
  ]
}

target "default" {
  name     = "${item.distro}-${item.release}"
  inherits = ["os"]
  matrix   = { item = RELEASES }

  # mkosi needs privileges to build the rootfs.
  entitlements = ["security.insecure"]
  contexts = {
    distro  = item.distro
    release = "${item.distro}/${item.release}"
  }

  tags        = image_tags(item.distro, item.tags)
  labels      = oci_labels(item)
  annotations = oci_annotations(item)
}
