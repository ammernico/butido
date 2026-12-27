# Build butido and package it with the git example repository, so the
# whole thing can be tested end to end with docker compose:
#
#   docker compose up --build
#
# See docker-compose.yml. This image is for testing, not production:
# butido needs access to a Docker daemon (the compose file mounts the
# host's socket), which is root-equivalent access to the host.

FROM rust:1.95-bookworm AS builder

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        libpq-dev \
        libssl-dev \
        pkg-config \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
# .git is copied on purpose: build.rs uses vergen to embed git information.
COPY . .
RUN cargo build --release --locked

FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
        libpq5 \
        libssl3 \
 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/target/release/butido /usr/local/bin/butido

# The example package repository, with a configuration matching
# docker-compose.yml (database host "db", Docker socket endpoint,
# stores under /data).
COPY examples/git/repo /repo
COPY docker/config.toml /repo/config.toml
COPY docker/entrypoint.sh /usr/local/bin/butido-entrypoint
RUN chmod +x /usr/local/bin/butido-entrypoint

WORKDIR /repo
ENTRYPOINT ["butido-entrypoint"]
