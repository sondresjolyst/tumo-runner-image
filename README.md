# tumo-runner-image

`ghcr.io/sondresjolyst/tumo-runner` is the stock [GitHub Actions runner image](https://github.com/actions/runner/pkgs/container/actions-runner) plus a C toolchain.

## Why

Self-hosted runners built from the stock image have no compiler. Jobs that build native extensions then fail. Examples are Ruby gems with C code, node-gyp modules and Python wheels without a prebuilt binary. GitHub-hosted runners have a compiler, so the same jobs work there.

## What it adds

- `build-essential`: gcc, g++, make, libc headers and dpkg-dev.
- `pkg-config`: lets build scripts find system libraries.

Nothing else changes. The image runs as the `runner` user (uid 1001) with the same entrypoint, working directory and environment as the stock image.

## What it is not

It has no language toolchains. Jobs install Java, Android SDK, Node, Ruby, Python and similar tools with setup actions at job time.

## Versions and rebuilds

The Dockerfile pins the stock image by tag and digest. Renovate updates both together.

Each push to `main` and a weekly scheduled run build the image, run a smoke test and push two tags:

- `<runner version>`, for example `2.339.0`. It moves with each rebuild.
- `<runner version>-<short commit sha>`, for example `2.339.0-abc1234`.

Every pushed image has a build provenance attestation.
