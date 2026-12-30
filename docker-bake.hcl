# SPDX-License-Identifier: Apache-2.0
# Copyright The HeimdallOS Authors.
#
# Build definition of every package. `docker buildx bake` builds the default
# group; `docker buildx bake <name>` builds one package and what it needs.
# A package that builds against another one names it as a context, and its
# Dockerfile copies it with `COPY --from=<name>`.

variable "REGISTRY" {
  default = "ghcr.io/heimdallos/pkgs"
}

variable "TAG" {
  default = "dev"
}

# Alpine provides the compilers and build tools, never a file of a package.
variable "ALPINE_IMAGE" {
  default = "docker.io/library/alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc"
}

# CACHE_SCOPE turns on the GitHub Actions cache, one scope per package and
# architecture. Leave it empty outside GitHub Actions.
variable "CACHE_SCOPE" {
  default = ""
}

function "tags" {
  params = [name]
  result = ["${REGISTRY}/${name}:${TAG}"]
}

function "cache_from" {
  params = [name]
  result = CACHE_SCOPE == "" ? [] : ["type=gha,scope=${CACHE_SCOPE}-${name}"]
}

function "cache_to" {
  params = [name]
  result = CACHE_SCOPE == "" ? [] : ["type=gha,mode=max,scope=${CACHE_SCOPE}-${name}"]
}

group "default" {
  targets = [
    "apparmor",
    "ca-certificates",
    "cni",
    "containerd",
    "cryptsetup",
    "dosfstools",
    "e2fsprogs",
    "fhs",
    "flannel-cni",
    "igzip",
    "iptables",
    "kmod",
    "libaio",
    "libarchive",
    "libattr",
    "libcap",
    "libgcrypt",
    "libgpg-error",
    "libinih",
    "libjansson",
    "libjson-c",
    "libmnl",
    "libnftnl",
    "libpopt",
    "libselinux",
    "libsepol",
    "libucontext",
    "liburcu",
    "lvm2",
    "mdadm",
    "musl",
    "nftables",
    "openssl",
    "pcre2",
    "runc",
    "systemd-udevd",
    "util-linux",
    "xfsprogs",
    "zlib",
    "zstd",
  ]
}

target "apparmor" {
  context    = "packages/apparmor"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("apparmor")
  cache-from = cache_from("apparmor")
  cache-to   = cache_to("apparmor")
}

target "ca-certificates" {
  context    = "packages/ca-certificates"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("ca-certificates")
  cache-from = cache_from("ca-certificates")
  cache-to   = cache_to("ca-certificates")
}

target "cni" {
  context    = "packages/cni"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    go = "target:go"
  }
  tags       = tags("cni")
  cache-from = cache_from("cni")
  cache-to   = cache_to("cni")
}

target "containerd" {
  context    = "packages/containerd"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    go = "target:go"
  }
  tags       = tags("containerd")
  cache-from = cache_from("containerd")
  cache-to   = cache_to("containerd")
}

target "cryptsetup" {
  context    = "packages/cryptsetup"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "util-linux" = "target:util-linux"
    lvm2 = "target:lvm2"
    "libjson-c" = "target:libjson-c"
    libpopt = "target:libpopt"
    "libgpg-error" = "target:libgpg-error"
    libgcrypt = "target:libgcrypt"
    libcap = "target:libcap"
    "systemd-udevd" = "target:systemd-udevd"
    libaio = "target:libaio"
  }
  tags       = tags("cryptsetup")
  cache-from = cache_from("cryptsetup")
  cache-to   = cache_to("cryptsetup")
}

target "dosfstools" {
  context    = "packages/dosfstools"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("dosfstools")
  cache-from = cache_from("dosfstools")
  cache-to   = cache_to("dosfstools")
}

target "e2fsprogs" {
  context    = "packages/e2fsprogs"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "util-linux" = "target:util-linux"
  }
  tags       = tags("e2fsprogs")
  cache-from = cache_from("e2fsprogs")
  cache-to   = cache_to("e2fsprogs")
}

target "fhs" {
  context    = "packages/fhs"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
  }
  tags       = tags("fhs")
  cache-from = cache_from("fhs")
  cache-to   = cache_to("fhs")
}

target "flannel-cni" {
  context    = "packages/flannel-cni"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    go = "target:go"
  }
  tags       = tags("flannel-cni")
  cache-from = cache_from("flannel-cni")
  cache-to   = cache_to("flannel-cni")
}

target "go" {
  context    = "packages/go"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  cache-from = cache_from("go")
  cache-to   = cache_to("go")
}

target "igzip" {
  context    = "packages/igzip"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("igzip")
  cache-from = cache_from("igzip")
  cache-to   = cache_to("igzip")
}

target "iptables" {
  context    = "packages/iptables"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    libmnl = "target:libmnl"
    libnftnl = "target:libnftnl"
  }
  tags       = tags("iptables")
  cache-from = cache_from("iptables")
  cache-to   = cache_to("iptables")
}

target "kmod" {
  context    = "packages/kmod"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("kmod")
  cache-from = cache_from("kmod")
  cache-to   = cache_to("kmod")
}

target "libaio" {
  context    = "packages/libaio"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libaio")
  cache-from = cache_from("libaio")
  cache-to   = cache_to("libaio")
}

target "libarchive" {
  context    = "packages/libarchive"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    zlib = "target:zlib"
    zstd = "target:zstd"
  }
  tags       = tags("libarchive")
  cache-from = cache_from("libarchive")
  cache-to   = cache_to("libarchive")
}

target "libattr" {
  context    = "packages/libattr"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libattr")
  cache-from = cache_from("libattr")
  cache-to   = cache_to("libattr")
}

target "libcap" {
  context    = "packages/libcap"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libcap")
  cache-from = cache_from("libcap")
  cache-to   = cache_to("libcap")
}

target "libgcrypt" {
  context    = "packages/libgcrypt"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "libgpg-error" = "target:libgpg-error"
  }
  tags       = tags("libgcrypt")
  cache-from = cache_from("libgcrypt")
  cache-to   = cache_to("libgcrypt")
}

target "libgpg-error" {
  context    = "packages/libgpg-error"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libgpg-error")
  cache-from = cache_from("libgpg-error")
  cache-to   = cache_to("libgpg-error")
}

target "libinih" {
  context    = "packages/libinih"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libinih")
  cache-from = cache_from("libinih")
  cache-to   = cache_to("libinih")
}

target "libjansson" {
  context    = "packages/libjansson"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libjansson")
  cache-from = cache_from("libjansson")
  cache-to   = cache_to("libjansson")
}

target "libjson-c" {
  context    = "packages/libjson-c"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libjson-c")
  cache-from = cache_from("libjson-c")
  cache-to   = cache_to("libjson-c")
}

target "libmnl" {
  context    = "packages/libmnl"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libmnl")
  cache-from = cache_from("libmnl")
  cache-to   = cache_to("libmnl")
}

target "libnftnl" {
  context    = "packages/libnftnl"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    libmnl = "target:libmnl"
  }
  tags       = tags("libnftnl")
  cache-from = cache_from("libnftnl")
  cache-to   = cache_to("libnftnl")
}

target "libpopt" {
  context    = "packages/libpopt"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libpopt")
  cache-from = cache_from("libpopt")
  cache-to   = cache_to("libpopt")
}

target "libselinux" {
  context    = "packages/libselinux"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    pcre2 = "target:pcre2"
    libsepol = "target:libsepol"
  }
  tags       = tags("libselinux")
  cache-from = cache_from("libselinux")
  cache-to   = cache_to("libselinux")
}

target "libsepol" {
  context    = "packages/libsepol"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libsepol")
  cache-from = cache_from("libsepol")
  cache-to   = cache_to("libsepol")
}

target "libucontext" {
  context    = "packages/libucontext"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("libucontext")
  cache-from = cache_from("libucontext")
  cache-to   = cache_to("libucontext")
}

target "liburcu" {
  context    = "packages/liburcu"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("liburcu")
  cache-from = cache_from("liburcu")
  cache-to   = cache_to("liburcu")
}

target "lvm2" {
  context    = "packages/lvm2"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    libaio = "target:libaio"
    "util-linux" = "target:util-linux"
    libcap = "target:libcap"
    "systemd-udevd" = "target:systemd-udevd"
  }
  tags       = tags("lvm2")
  cache-from = cache_from("lvm2")
  cache-to   = cache_to("lvm2")
}

target "mdadm" {
  context    = "packages/mdadm"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "systemd-udevd" = "target:systemd-udevd"
  }
  tags       = tags("mdadm")
  cache-from = cache_from("mdadm")
  cache-to   = cache_to("mdadm")
}

target "musl" {
  context    = "packages/musl"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
  }
  tags       = tags("musl")
  cache-from = cache_from("musl")
  cache-to   = cache_to("musl")
}

target "nftables" {
  context    = "packages/nftables"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    libmnl = "target:libmnl"
    libnftnl = "target:libnftnl"
    libjansson = "target:libjansson"
  }
  tags       = tags("nftables")
  cache-from = cache_from("nftables")
  cache-to   = cache_to("nftables")
}

target "openssl" {
  context    = "packages/openssl"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("openssl")
  cache-from = cache_from("openssl")
  cache-to   = cache_to("openssl")
}

target "pcre2" {
  context    = "packages/pcre2"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("pcre2")
  cache-from = cache_from("pcre2")
  cache-to   = cache_to("pcre2")
}

target "runc" {
  context    = "packages/runc"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    go = "target:go"
  }
  tags       = tags("runc")
  cache-from = cache_from("runc")
  cache-to   = cache_to("runc")
}

target "systemd-udevd" {
  context    = "packages/systemd-udevd"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "util-linux" = "target:util-linux"
    libcap = "target:libcap"
    kmod = "target:kmod"
    libucontext = "target:libucontext"
  }
  tags       = tags("systemd-udevd")
  cache-from = cache_from("systemd-udevd")
  cache-to   = cache_to("systemd-udevd")
}

target "toolchain" {
  context    = "packages/toolchain"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    musl = "target:musl"
  }
  cache-from = cache_from("toolchain")
  cache-to   = cache_to("toolchain")
}

target "util-linux" {
  context    = "packages/util-linux"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("util-linux")
  cache-from = cache_from("util-linux")
  cache-to   = cache_to("util-linux")
}

target "xfsprogs" {
  context    = "packages/xfsprogs"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
    "util-linux" = "target:util-linux"
    libinih = "target:libinih"
    liburcu = "target:liburcu"
  }
  tags       = tags("xfsprogs")
  cache-from = cache_from("xfsprogs")
  cache-to   = cache_to("xfsprogs")
}

target "zlib" {
  context    = "packages/zlib"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("zlib")
  cache-from = cache_from("zlib")
  cache-to   = cache_to("zlib")
}

target "zstd" {
  context    = "packages/zstd"
  args = {
    ALPINE_IMAGE = ALPINE_IMAGE
  }
  contexts = {
    hack = "./hack"
    toolchain = "target:toolchain"
  }
  tags       = tags("zstd")
  cache-from = cache_from("zstd")
  cache-to   = cache_to("zstd")
}

# The smoke test of the assembled packages; see test/rootfs/check.sh.
target "smoke" {
  context = "test/rootfs"
  target  = "smoke"
  contexts = {
    apparmor = "target:apparmor"
    "ca-certificates" = "target:ca-certificates"
    cni = "target:cni"
    containerd = "target:containerd"
    cryptsetup = "target:cryptsetup"
    dosfstools = "target:dosfstools"
    e2fsprogs = "target:e2fsprogs"
    fhs = "target:fhs"
    "flannel-cni" = "target:flannel-cni"
    igzip = "target:igzip"
    iptables = "target:iptables"
    kmod = "target:kmod"
    libaio = "target:libaio"
    libarchive = "target:libarchive"
    libattr = "target:libattr"
    libcap = "target:libcap"
    libgcrypt = "target:libgcrypt"
    "libgpg-error" = "target:libgpg-error"
    libinih = "target:libinih"
    libjansson = "target:libjansson"
    "libjson-c" = "target:libjson-c"
    libmnl = "target:libmnl"
    libnftnl = "target:libnftnl"
    libpopt = "target:libpopt"
    libselinux = "target:libselinux"
    libsepol = "target:libsepol"
    libucontext = "target:libucontext"
    liburcu = "target:liburcu"
    lvm2 = "target:lvm2"
    mdadm = "target:mdadm"
    musl = "target:musl"
    nftables = "target:nftables"
    pcre2 = "target:pcre2"
    runc = "target:runc"
    "systemd-udevd" = "target:systemd-udevd"
    "util-linux" = "target:util-linux"
    xfsprogs = "target:xfsprogs"
    zlib = "target:zlib"
    zstd = "target:zstd"
    toolchain = "target:toolchain"
  }
  output = ["type=cacheonly"]
}
