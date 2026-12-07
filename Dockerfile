# syntax=docker/dockerfile:1

# ---- Build ----
FROM rust:1-slim-trixie AS builder
WORKDIR /src

# Cargo.lock is git-ignored; if you have one locally it is used, which pins dependency versions.
COPY Cargo.toml Cargo.lock* ./
COPY src ./src

# The cache mounts keep downloaded crates and compiled dependencies between builds.
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/src/target \
    cargo build --release \
 && cp target/release/stalker-search /usr/local/bin/stalker-search

# ---- Run ----
# Same Debian release as the builder, so the binary's glibc matches.
FROM debian:trixie-slim

RUN useradd --create-home --uid 10001 stalker
COPY --from=builder /usr/local/bin/stalker-search /usr/local/bin/stalker-search

USER stalker
EXPOSE 7878

# 0.0.0.0 so a published port can reach the UI; --no-open because there is no desktop browser
# in the container; --stay-running so closing the browser tab doesn't stop the container.
ENTRYPOINT ["stalker-search"]
CMD ["ui", "--host", "0.0.0.0", "--port", "7878", "--no-open", "--stay-running"]
