# APT-based OS images: builds rootfs using mkosi and the APT package manager.

variable "GITHUB_SHA" { default = "" }
variable "REGISTRY" { default = "ghcr.io/muqtxdir/container-images" }
variable "REPOSITORY_URL" { default = "https://github.com/Muqtxdir/container-images" }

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
  params = [title, description, version]
  result = {
    for key, value in {
      "org.opencontainers.image.title"       = title
      "org.opencontainers.image.description" = description
      "org.opencontainers.image.version"     = version
      "org.opencontainers.image.url"         = REPOSITORY_URL
      "org.opencontainers.image.source"      = REPOSITORY_URL
      "org.opencontainers.image.revision"    = GITHUB_SHA
      "org.opencontainers.image.vendor"      = "Muqtxdir"
      "org.opencontainers.image.authors"     = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

# The same metadata on the image index and manifest.
function "oci_annotations" {
  params = [title, description, version]
  result = [for key, value in oci_labels(title, description, version) : "index,manifest:${key}=${value}"]
}

function "image_tags" {
  params = [name, tags]
  result = [for tag in tags : "${REGISTRY}/${name}:${tag}"]
}

variable "RELEASES" {
  default = [
    { distro = "debian", release = "stable", version = "13", tags = ["stable", "latest", "13"] },
    { distro = "debian", release = "testing", version = "", tags = ["testing"] },
    { distro = "debian", release = "unstable", version = "", tags = ["unstable"] },
    { distro = "ubuntu", release = "lts", version = "26.04", tags = ["lts", "latest", "resolute", "26.04"] },
    { distro = "ubuntu", release = "rolling", version = "26.10", tags = ["rolling", "stonking", "26.10"] },
  ]
}

variable "DESCRIPTIONS" {
  default = {
    debian = "Debian is a Linux distribution that's composed entirely of free and open-source software."
    ubuntu = "Ubuntu is a Debian-based Linux operating system based on free software."
  }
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
  labels      = oci_labels(item.distro, DESCRIPTIONS[item.distro], item.version)
  annotations = oci_annotations(item.distro, DESCRIPTIONS[item.distro], item.version)
}
