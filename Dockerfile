FROM ghcr.io/actions/actions-runner:2.339.1@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f

LABEL org.opencontainers.image.source="https://github.com/sondresjolyst/tumo-runner-image" \
      org.opencontainers.image.description="The stock GitHub Actions runner image plus a C toolchain, the GitHub CLI and zstd" \
      org.opencontainers.image.licenses="MIT"

USER root

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# The GitHub CLI comes from GitHub's signed apt repository. The keyring checksum is the one published in the cli/cli install docs.
RUN curl -fsSL -o /etc/apt/keyrings/githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    && echo "6084d5d7bd8e288441e0e94fc6275570895da18e6751f70f057485dc2d1a811b  /etc/apt/keyrings/githubcli-archive-keyring.gpg" | sha256sum -c - \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list

# build-essential brings gcc, g++, make, libc6-dev and dpkg-dev, which native extensions compile with.
# pkg-config lets extconf.rb, node-gyp and setup.py find system libraries.
# gh lets workflows call the GitHub API the same way as on GitHub-hosted runners.
# zstd lets actions/cache compress with zstd instead of falling back to gzip.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        gh \
        pkg-config \
        zstd \
    && rm -rf /var/lib/apt/lists/*

USER runner
