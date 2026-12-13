FROM --platform=linux/amd64 debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    unzip \
    gettext-base \
    procps \
    jq \
    xz-utils \
    libicu72 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash rimworld

LABEL maintainer="support@indifferentbroccoli.com" \
    name="indifferentbroccoli/rimworld-together-server-docker" \
    github="https://github.com/indifferentbroccoli/rimworld-together-server-docker" \
    dockerhub="https://hub.docker.com/r/indifferentbroccoli/rimworld-together-server-docker"

ENV HOME=/home/rimworld \
    SERVER_DIR=/rimworld

COPY --chown=rimworld:rimworld ./scripts /home/rimworld/server/

COPY branding /branding

RUN mkdir -p /rimworld && \
    chown -R rimworld:rimworld /rimworld && \
    chmod -R 777 /rimworld && \
    chmod +x /home/rimworld/server/*.sh

USER rimworld

WORKDIR /home/rimworld/server

HEALTHCHECK --start-period=5m \
            CMD pgrep "rimworld" > /dev/null || exit 1

ENTRYPOINT ["/home/rimworld/server/init.sh"]