FROM ghcr.io/actions/actions-runner:2.339.0@sha256:10b27a808cadac719f97ba54e0aad3f97de2809fae33a9d7c0e7173147952359

LABEL org.opencontainers.image.source="https://github.com/sondresjolyst/tumo-runner-image" \
      org.opencontainers.image.description="The stock GitHub Actions runner image plus a C toolchain" \
      org.opencontainers.image.licenses="MIT"

USER root

# build-essential brings gcc, g++, make, libc6-dev and dpkg-dev, which native extensions compile with.
# pkg-config lets extconf.rb, node-gyp and setup.py find system libraries.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

USER runner
