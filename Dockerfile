FROM ghcr.io/actions/actions-runner:2.339.1@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f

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
