# APT-based OS images: builds rootfs using mkosi and the APT package manager.

variable "GITHUB_SHA" { default = "" }
variable "REGISTRIES" { default = ["ghcr.io/muqtxdir/container-images", "quay.io/muqtxdir/container-images"] }
variable "REPOSITORY_URL" { default = "https://github.com/Muqtxdir/container-images" }
variable "SITE_URL" { default = "https://muqtxdir.com/containers" }
# mkosi and the distro keyrings, for amd64 and arm64.
variable "MKOSI_IMAGE" { default = "docker-image://ghcr.io/slipstage/images/mkosi:latest" }

target "os" {
  pull       = true
  dockerfile = "Dockerfile"
  # Scheduled builds must pick up package updates, not a cached rootfs.
  no-cache-filter = ["rootfs"]
  attest          = ["type=provenance,mode=max", "type=sbom"]
  output          = ["type=image,compression=zstd,oci-mediatypes=true,force-compression=true"]
}

# MKOSI_IMAGE with apt-transport-oci and zarya's key, so apt can read zarya's archive.
target "zarya-mkosi" {
  context    = "zarya"
  dockerfile = "mkosi.Dockerfile"
  contexts = {
    mkosi-image       = MKOSI_IMAGE
    apt-transport-oci = "https://github.com/Muqtxdir/apt-transport-oci.git#fix/mirror-sources"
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
  result = flatten([
    for registry in REGISTRIES : [
      for tag in tags : "${registry}/${name}:${tag}-${split("/", BAKE_LOCAL_PLATFORM)[1]}"
    ]
  ])
}

variable "TITLES" {
  default = {
    debian = "Debian"
    ubuntu = "Ubuntu"
    zarya  = "zarya"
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
    {
      distro = "zarya", release = "lts", version = "", tags = ["lts"],
      description = "zarya LTS, Debian stable from zarya’s own archive at ghcr.io/muqtxdir/zarya-oci."
    },
    {
      distro = "zarya", release = "latest", version = "", tags = ["latest"],
      description = "zarya latest, Debian testing from zarya’s own archive at ghcr.io/muqtxdir/zarya-oci."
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
    distro      = item.distro
    release     = "${item.distro}/${item.release}"
    mkosi-image = item.distro == "zarya" ? "target:zarya-mkosi" : MKOSI_IMAGE
  }

  tags        = image_tags(item.distro, item.tags)
  labels      = oci_labels(item)
  annotations = oci_annotations(item)
}
