# tumo-runner-image

`ghcr.io/sondresjolyst/tumo-runner` is the stock [GitHub Actions runner image](https://github.com/actions/runner/pkgs/container/actions-runner) plus a C toolchain, the GitHub CLI and zstd.

## Why

Self-hosted runners built from the stock image have no compiler. Jobs that build native extensions then fail. Examples are Ruby gems with C code, node-gyp modules and Python wheels without a prebuilt binary. GitHub-hosted runners have a compiler, so the same jobs work there.

The stock image also lacks `gh`, which GitHub-hosted runners have. Steps that call `gh` fail without it.

GitHub-hosted runners also have `zstd`. Without it, `actions/cache` falls back to gzip, which is much slower on large caches.

## What it adds

- `build-essential`: gcc, g++, make, libc headers and dpkg-dev.
- `pkg-config`: lets build scripts find system libraries.
- `gh`: the GitHub CLI, from GitHub's signed apt repository.
- `zstd`: the compressor `actions/cache` uses when it is installed.

Nothing else changes. The image runs as the `runner` user (uid 1001) with the same entrypoint, working directory and environment as the stock image.

## What it is not

It has no language toolchains. Jobs install Java, Android SDK, Node, Ruby, Python and similar tools with setup actions at job time.

## Versions and rebuilds

The Dockerfile pins the stock image by tag and digest. Renovate updates both together, and that is how the image gets base and security updates. There are no scheduled rebuilds, so the same commit gives the same image.

Each push to `main` builds the image, runs a smoke test and pushes two tags:

- `<runner version>`, for example `2.339.0`. It moves to the newest build.
- `<runner version>-<short commit sha>-<run number>`, for example `2.339.0-abc1234-12`. It is unique per build.

Every pushed image has a build provenance attestation. The cluster pins the image by digest, not by tag.

## First push

The package on ghcr.io is private after the first push. The owner must set it to public once in the package settings. Check it with an anonymous pull:

```sh
docker logout ghcr.io
docker pull ghcr.io/sondresjolyst/tumo-runner:<tag>
```
