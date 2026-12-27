FROM debian:bookworm-slim

# Build image for the git example: C toolchain, Python for the packaging
# scripts, and git's build dependencies.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential \
      python3 \
      perl \
      gettext \
      libcurl4-openssl-dev \
      libexpat1-dev \
      libssl-dev \
      zlib1g-dev \
 && rm -rf /var/lib/apt/lists/*
