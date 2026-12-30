# HeimdallOS packages

This repository builds the software that the HeimdallOS root filesystem is made of: the C library, the storage and network tools, the container runtime and the libraries they need. Each package is a container image with the files of one upstream project laid out the way the root filesystem expects them. The image build of [HeimdallOS](https://github.com/HeimdallOS/heimdall) copies these images into the root filesystem, the same way it copies the packages that Sidero Labs publishes for Talos Linux.

Today HeimdallOS can be built on either set. `make BASE=sidero` uses the packages from `ghcr.io/siderolabs`, and `make BASE=heimdall` uses the packages from this repository for the userspace and keeps Sidero's kernel. Design 0004 in the heimdall repository (`docs/design/0004-own-package-base.md`) explains why we build our own packages, how we check that they are compatible, and in which order the rest follows.

## What is here

| Path | What it is |
|---|---|
| `packages/<name>/Dockerfile` | The recipe of one package: the upstream version and its SHA-256, the build, and the files it installs |
| `packages/toolchain` | The build environment: Alpine's compilers with our own musl laid over Alpine's |
| `packages/go` | The build environment with Go, for containerd, runc and the CNI plugins |
| `docker-bake.hcl` | Which package builds against which; `docker buildx bake` reads it |
| `test/rootfs` | Assembles the packages as the root filesystem does and checks that every program finds its libraries and starts |
| `hack/compare-sidero.sh` | Lists the files of one of our packages next to the files of the Sidero package of the same name |

## Building

Builds run in BuildKit. Run them on a HeimdallOS CI runner or in a build pod, not on a laptop.

```sh
make                       # every package, for linux/amd64
make PLATFORM=linux/arm64  # every package, for linux/arm64
make e2fsprogs             # one package and the packages it needs
make smoke                 # check the assembled set
```

The `build` workflow builds for amd64 on our self-hosted runners and for arm64 on the arm64 runners of GitHub. On every pull request it builds every package for both, checks the assembled set, compares each package with the Sidero package and writes the build time of each package to the job summary. A push to `main` publishes every package as `ghcr.io/heimdallos/pkgs/<name>:<commit>` and `:edge`; a tag `vX.Y.Z` publishes `:vX.Y.Z`.

## How a recipe is written

Every recipe starts from the upstream release archive, pinned by version and SHA-256 in build arguments. `hack/fetch.sh` downloads the archive and stops the build if the checksum does not match. The build installs into `/out`, and `hack/finish.sh` moves anything installed into `/bin`, `/sbin` or `/lib` under `/usr`, removes documentation, and writes an SPDX document to `/usr/share/spdx/<name>.spdx.json`, which the SBOM of the HeimdallOS image is built from.

Alpine provides the compilers and build tools, never a file of a package: every library a package links against is one of our packages, and musl is built from source before anything else.

## Clean-room note

These recipes were written from the upstream projects' own build instructions. We did not copy, adapt or read the recipes of `siderolabs/pkgs`, `siderolabs/tools` or `siderolabs/toolchain`. To stay compatible with HeimdallOS we looked only at what Sidero's published images contain: the file paths, modes and link targets, the shared libraries each program needs and the upstream versions listed in their SPDX documents. `hack/compare-sidero.sh` and the base manifest in the heimdall repository make that comparison with the built images, never with recipe sources.

## License

The recipes, scripts and workflows in this repository are licensed under the Apache License, Version 2.0; see [LICENSE](LICENSE). Each package keeps the license of its upstream project, which its SPDX document records.
