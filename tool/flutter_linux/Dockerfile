FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip xz-utils \
    libglu1-mesa libgtk-3-0 libasound2t64 libnss3 \
    && rm -rf /var/lib/apt/lists/*

# The runner mounts its own Flutter SDK, app copy, and package cache.
ENV CI=true FLUTTER_SUPPRESS_ANALYTICS=true PUB_CACHE=/pub-cache
WORKDIR /work
